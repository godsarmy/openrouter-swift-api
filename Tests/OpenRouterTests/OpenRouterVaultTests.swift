import Foundation
import OpenRouter
import XCTest

#if canImport(FoundationNetworking)
  import FoundationNetworking
#endif

private let secretValue = "test-value-to-redact"

final class OpenRouterVaultTests: XCTestCase {
  func testVaultOperations() async throws {
    let vault = makeClient().vault
    let intern = "intern/a?"
    let name = "name#雪"
    let write = VaultSecretWriteRequest(value: secretValue, hosts: ["api.example.com"])

    let workspace = try await vault.listSecrets(limit: 4, offset: 2)
    XCTAssertTrue(workspace.hasMore)
    XCTAssertNil(workspace.data.first?.hosts)
    XCTAssertNil(workspace.data.first?.fingerprint)

    let internSecrets = try await vault.listInternSecrets(internID: intern)
    XCTAssertFalse(internSecrets.hasMore)
    let effective = try await vault.listEffectiveSecrets(internID: intern, offset: 1)
    XCTAssertEqual(effective.data.first?.scope, "attached")
    let workspaceSecret = try await vault.storeSecret(name: name, write)
    let internSecret = try await vault.storeInternSecret(internID: intern, name: name, write)
    XCTAssertEqual(workspaceSecret.data.hosts, ["api.example.com"])
    XCTAssertEqual(internSecret.data.fingerprint, "fp")

    let copied = try await vault.copySecretsToIntern(internID: intern, .init(names: ["token"]))
    XCTAssertEqual(copied.data.map(\.name), ["token"])
    try await vault.deleteSecret(name: name)
    try await vault.deleteInternSecret(internID: intern, name: name)
  }

  func testSecretValueDoesNotAppearInDiagnostics() async throws {
    let write = VaultSecretWriteRequest(value: secretValue, hosts: ["api.example.com"])
    var dumped = ""
    dump(write, to: &dumped)
    for description in [String(describing: write), String(reflecting: write), dumped] {
      XCTAssertFalse(description.contains(secretValue))
    }
    do {
      _ = try await makeClient().storeVaultSecret(name: "invalid", write)
      XCTFail("Expected API error")
    } catch let error as OpenRouterError {
      XCTAssertEqual(error, .apiError(statusCode: 400, code: 400, message: nil, rawBody: nil))
    }
  }

  func testInternConnectionsAndScopedRouting() async throws {
    let client = makeClient()
    let workspace = try await client.vault.listInternConnections(internID: "intern/a?")
    XCTAssertEqual(workspace.data.map(\.key), ["github", "mcp:example.com"])
    XCTAssertNil(workspace.routing)
    XCTAssertNil(workspace.routingText)

    let own = try await makeClient(key: "intern-key").listInternConnections(internID: "own")
    let routing = try XCTUnwrap(own.routing)
    XCTAssertEqual(routing.agentID, "own")
    XCTAssertEqual(routing.mcpOrigins.first?.routes.first?.pathPrefix, "/mcp")
    XCTAssertNil(routing.mcpOrigins.first?.status)
    XCTAssertEqual(routing.customOrigins.first?.status.failure, "expired")
    XCTAssertEqual(routing.github.apps.first?.installations.first?.coverage?.repositoryCount, 2)
    XCTAssertNil(routing.secrets.first?.hosts)
    XCTAssertEqual(own.routingText, "GitHub")
    do {
      _ = try await client.vault.listInternConnections(internID: "foreign")
      XCTFail("Expected inaccessible intern to return 404")
    } catch let error as OpenRouterError {
      XCTAssertTrue(error.isNotFound)
    }
  }

  private func makeClient(key: String = "workspace-key") -> OpenRouterClient {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [VaultOfflineProtocol.self]
    return OpenRouterClient(apiKey: key, session: URLSession(configuration: config))
  }
}

private final class VaultOfflineProtocol: URLProtocol {
  override class func canInit(with request: URLRequest) -> Bool { true }
  override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

  override func startLoading() {
    do {
      let url = try XCTUnwrap(request.url)
      let components = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))
      let expectedKey =
        url.path == "/api/v1/vault/interns/own/connections" ? "intern-key" : "workspace-key"
      XCTAssertEqual(request.value(forHTTPHeaderField: "Authorization"), "Bearer \(expectedKey)")
      let workspace = "/api/v1/vault/secrets"
      let intern = "/api/v1/vault/interns/intern%2Fa%3F"
      let internSecrets = intern + "/secrets"
      let name = "/name%23%E9%9B%AA"
      let metadata =
        #"{"name":"token","hosts":["api.example.com"],"fingerprint":"fp","created_at":"now"}"#
      var status = 200
      let json: String
      switch (request.httpMethod, components.percentEncodedPath) {
      case ("GET", intern + "/connections"):
        XCTAssertNil(components.query)
        json =
          #"{"data":[{"key":"github"},{"key":"mcp:example.com"}],"routing":null,"routing_text":null}"#
      case ("GET", "/api/v1/vault/interns/own/connections"):
        json = """
          {"data":[{"key":"github"}],"routing_text":"GitHub","routing":{
            "agent_id":"own","read_at":"2026-12-09T00:00:00Z",
            "github":{"apps":[{"app_id":null,"app_slug":"app","scope":"workspace",
              "installations":[{"credential_id":"id","account":"Example","account_type":"organization",
                "is_enabled":true,"is_off_for_intern":false,"holds_token":true,"shadowed_by":null,
                "coverage":{"selection":"selected","repository_count":2,"checked_at":"now"}}],
              "member_links":[]}],"tokens":[]},
            "google":{"accounts":[]},"slack":{"member_links":[]},"host_rules":[],
            "mcp_origins":[{"host":"example.com","account_key":null,"is_personal":true,
              "routes":[{"host":"example.com","path_prefix":"/mcp"}],"status":null}],
            "custom_origins":[{"host":"custom.example","path_prefix":null,
              "status":{"state":"failing","failure":"expired"}}],
            "secrets":[{"name":"legacy","hosts":null,"scope":"workspace","created_at":"now"}]}}
          """
      case ("GET", "/api/v1/vault/interns/foreign/connections"):
        status = 404
        json = #"{"error":{"code":404,"message":"Not found"}}"#
      case ("GET", workspace):
        XCTAssertEqual(
          components.queryItems,
          [.init(name: "limit", value: "4"), .init(name: "offset", value: "2")])
        json =
          #"{"data":[{"name":"legacy","hosts":null,"fingerprint":null,"created_at":"now"}],"has_more":true}"#
      case ("GET", internSecrets):
        XCTAssertNil(components.query)
        json = #"{"data":[\#(metadata)],"has_more":false}"#
      case ("GET", intern + "/effective-secrets"):
        XCTAssertEqual(components.queryItems, [.init(name: "offset", value: "1")])
        json =
          #"{"data":[{"name":"token","hosts":null,"fingerprint":null,"created_at":"now","scope":"attached"}],"has_more":false}"#
      case ("PUT", workspace + name), ("PUT", internSecrets + name):
        XCTAssertNil(components.query)
        let body = try requestBody()
        XCTAssertEqual(body["value"] as? String, secretValue)
        XCTAssertEqual(body["hosts"] as? [String], ["api.example.com"])
        json = #"{"data":\#(metadata)}"#
      case ("PUT", workspace + "/invalid"):
        status = 400
        json = #"{"error":{"code":400,"message":"Rejected \#(secretValue)"}}"#
      case ("DELETE", workspace + name), ("DELETE", internSecrets + name):
        status = 204
        json = ""
      case ("POST", internSecrets + "/copy"):
        XCTAssertEqual(try requestBody()["names"] as? [String], ["token"])
        json = #"{"data":[\#(metadata)]}"#
      default:
        XCTFail("Unexpected Vault request path \(components.percentEncodedPath)")
        throw URLError(.badURL)
      }
      let response = try XCTUnwrap(
        HTTPURLResponse(
          url: url, statusCode: status, httpVersion: nil,
          headerFields: ["Content-Type": "application/json"]))
      client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
      if !json.isEmpty { client?.urlProtocol(self, didLoad: Data(json.utf8)) }
      client?.urlProtocolDidFinishLoading(self)
    } catch {
      client?.urlProtocol(self, didFailWithError: error)
    }
  }

  private func requestBody() throws -> [String: Any] {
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
    return try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
  }

  override func stopLoading() {}
}
