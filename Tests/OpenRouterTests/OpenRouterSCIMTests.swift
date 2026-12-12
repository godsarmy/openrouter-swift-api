import Foundation
import OpenRouter
import XCTest

#if canImport(FoundationNetworking)
  import FoundationNetworking
#endif

final class OpenRouterSCIMTests: XCTestCase {
  func testGroupsAndMappingLifecycle() async throws {
    let client = makeClient().scim
    let groups = try await client.listGroups(
      offset: 2, limit: 10, displayName: "Ops + R&D", externalID: "id/雪")
    XCTAssertEqual(groups.totalCount, 3)
    XCTAssertNil(groups.data.first?.externalID)

    let id = "map/a?#%雪"
    let mappings = try await client.listGroupMappings()
    XCTAssertEqual(mappings.totalCount, 1)
    let created = try await client.createGroupMapping(
      .init(scimGroupID: "group-id", workspaceID: "workspace-id", role: .member))
    XCTAssertEqual(created.data.role, "member")
    let fetched = try await client.getGroupMapping(id: id)
    XCTAssertEqual(fetched.data.workspaceID, "workspace-id")
    let updated = try await client.updateGroupMapping(id: id, .init(role: .admin))
    XCTAssertEqual(updated.data.role, "admin")

    for keepMembers in [false, true] {
      let options = RequestOptions(extraHeaders: ["X-Expected-Keep": String(keepMembers)])
      let deleted = try await client.deleteGroupMapping(
        id: id, keepMembers: keepMembers, options: options)
      XCTAssertTrue(deleted.deleted)
    }
  }

  func testAsyncSyncJobAndErrors() async throws {
    let client = makeClient()
    let queued = try await client.createSCIMSyncJob()
    XCTAssertEqual(queued.data.status, "queued")
    XCTAssertNil(queued.data.finishedAt)
    XCTAssertNil(queued.data.syncedGroups)

    let completed = try await client.scim.getSyncJob(id: queued.data.id)
    XCTAssertEqual(completed.data.status, "succeeded")
    XCTAssertEqual(completed.data.syncedGroups, 2)
    XCTAssertEqual(completed.data.errorMessage, "optional_work_failed")

    do {
      _ = try await client.getSCIMSyncJob(id: "missing")
      XCTFail("Expected API error")
    } catch let error as OpenRouterError {
      XCTAssertEqual(error.statusCode, 404)
    }
    do {
      _ = try await makeClient(key: nil).listSCIMGroups()
      XCTFail("Expected missing key")
    } catch let error as OpenRouterError {
      XCTAssertEqual(error, .missingAPIKey)
    }
  }

  func testOrganizationRoleMappings() async throws {
    let scim = makeClient().scim
    let listed = try await scim.listOrganizationRoleMappings()
    XCTAssertTrue(listed.roleMappingEnabled)
    XCTAssertEqual(listed.totalCount, 1)
    XCTAssertNil(listed.data.first?.scimGroupID)
    XCTAssertEqual(listed.data.first?.precedence, 1)
    let created = try await scim.createOrganizationRoleMapping(
      .init(scimGroupID: "group-id", role: .admin))
    XCTAssertEqual(created.data.scimGroupID, "group-id")
    let deleted = try await scim.deleteOrganizationRoleMapping(id: created.data.id)
    XCTAssertTrue(deleted.deleted)
    do {
      _ = try await scim.deleteOrganizationRoleMapping(id: "last-admin")
      XCTFail("Expected conflict")
    } catch let error as OpenRouterError {
      XCTAssertEqual(error.statusCode, 409)
    }
  }

  private func makeClient(key: String? = "management-key") -> OpenRouterClient {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [SCIMOfflineProtocol.self]
    let session = URLSession(configuration: configuration)
    return key.map { OpenRouterClient(apiKey: $0, session: session) }
      ?? OpenRouterClient(session: session)
  }
}

private final class SCIMOfflineProtocol: URLProtocol {
  override class func canInit(with request: URLRequest) -> Bool { true }
  override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

  override func startLoading() {
    do {
      let url = try XCTUnwrap(request.url)
      let components = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))
      XCTAssertEqual(request.value(forHTTPHeaderField: "Authorization"), "Bearer management-key")
      let root = "/api/v1/scim"
      let mappings = root + "/group-mappings"
      let mapping = mappings + "/map%2Fa%3F%23%25%E9%9B%AA"
      let jobs = root + "/sync-jobs"
      let member =
        #"{"id":"map","organization_id":"org","scim_group_id":"group-id","workspace_id":"workspace-id","role":"member","created_at":"now","updated_at":"now"}"#
      let roleMappings = root + "/organization-role-mappings"
      let roleMapping =
        #"{"id":"role/a","scim_group_id":null,"scim_group_display_name":"Engineering","role":"admin","precedence":1,"created_at":"now","updated_at":"now"}"#
      let status: Int
      let json: String
      switch (request.httpMethod, components.percentEncodedPath) {
      case ("GET", roleMappings):
        XCTAssertNil(components.query)
        status = 200
        json = #"{"data":[\#(roleMapping)],"role_mapping_enabled":true,"total_count":1}"#
      case ("POST", roleMappings):
        XCTAssertEqual(try requestBody(), ["scim_group_id": "group-id", "role": "admin"])
        status = 201
        json = #"{"data":\#(roleMapping.replacingOccurrences(of: "null", with: #""group-id""#))}"#
      case ("DELETE", roleMappings + "/role%2Fa"):
        XCTAssertNil(components.query)
        status = 200
        json = #"{"deleted":true}"#
      case ("DELETE", roleMappings + "/last-admin"):
        status = 409
        json = #"{"error":{"code":409,"message":"Last admin mapping"}}"#
      case ("GET", root + "/groups"):
        XCTAssertEqual(
          components.queryItems,
          [
            .init(name: "offset", value: "2"), .init(name: "limit", value: "10"),
            .init(name: "display_name", value: "Ops + R&D"),
            .init(name: "external_id", value: "id/雪"),
          ])
        XCTAssertTrue(components.percentEncodedQuery?.contains("%2B") == true)
        status = 200
        json =
          #"{"data":[{"id":"group-id","organization_id":"org","display_name":"Ops","external_id":null,"created_at":"now","updated_at":"now"}],"total_count":3}"#
      case ("GET", mappings):
        XCTAssertNil(components.query)
        status = 200
        json = "{\"data\":[\(member)],\"total_count\":1}"
      case ("GET", mapping):
        status = 200
        json = "{\"data\":\(member)}"
      case ("POST", mappings):
        XCTAssertEqual(
          try requestBody(),
          [
            "scim_group_id": "group-id", "workspace_id": "workspace-id", "role": "member",
          ])
        status = 201
        json = "{\"data\":\(member)}"
      case ("PATCH", mapping):
        XCTAssertEqual(try requestBody(), ["role": "admin"])
        status = 200
        json = "{\"data\":\(member.replacingOccurrences(of: #""member""#, with: #""admin""#))}"
      case ("DELETE", mapping):
        XCTAssertEqual(
          components.queryItems,
          [
            .init(name: "keep_members", value: request.value(forHTTPHeaderField: "X-Expected-Keep"))
          ])
        status = 200
        json = #"{"deleted":true}"#
      case ("POST", jobs):
        XCTAssertNil(request.httpBody)
        XCTAssertNil(request.httpBodyStream)
        status = 202
        json =
          #"{"data":{"id":"job/1","status":"queued","synced_groups":null,"deleted_groups":null,"error_message":null,"created_at":"now","started_at":null,"finished_at":null}}"#
      case ("GET", jobs + "/job%2F1"):
        status = 200
        json =
          #"{"data":{"id":"job/1","status":"succeeded","synced_groups":2,"deleted_groups":0,"error_message":"optional_work_failed","created_at":"now","started_at":"now","finished_at":"later"}}"#
      case ("GET", jobs + "/missing"):
        status = 404
        json = #"{"error":{"code":404,"message":"Job not found"}}"#
      default:
        XCTFail("Unexpected SCIM request \(request)")
        throw URLError(.badURL)
      }
      let response = try XCTUnwrap(
        HTTPURLResponse(
          url: url, statusCode: status, httpVersion: nil,
          headerFields: ["Content-Type": "application/json"]))
      client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
      client?.urlProtocol(self, didLoad: Data(json.utf8))
      client?.urlProtocolDidFinishLoading(self)
    } catch {
      client?.urlProtocol(self, didFailWithError: error)
    }
  }

  private func requestBody() throws -> [String: String] {
    var data = request.httpBody ?? Data()
    if let stream = request.httpBodyStream {
      stream.open()
      defer { stream.close() }
      var buffer = [UInt8](repeating: 0, count: 1024)
      while stream.hasBytesAvailable {
        let count = stream.read(&buffer, maxLength: buffer.count)
        if count <= 0 { break }
        data.append(contentsOf: buffer.prefix(count))
      }
    }
    return try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: String])
  }

  override func stopLoading() {}
}
