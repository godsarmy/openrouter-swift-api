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

  private func makeClient() -> OpenRouterClient {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [VaultOfflineProtocol.self]
    return OpenRouterClient(apiKey: "workspace-key", session: URLSession(configuration: config))
  }
}

private final class VaultOfflineProtocol: URLProtocol {
  override class func canInit(with request: URLRequest) -> Bool { true }
  override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

  override func startLoading() {
    do {
      let url = try XCTUnwrap(request.url)
      let components = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))
      XCTAssertEqual(request.value(forHTTPHeaderField: "Authorization"), "Bearer workspace-key")
      let workspace = "/api/v1/vault/secrets"
      let intern = "/api/v1/vault/interns/intern%2Fa%3F"
      let internSecrets = intern + "/secrets"
      let name = "/name%23%E9%9B%AA"
      let metadata =
        #"{"name":"token","hosts":["api.example.com"],"fingerprint":"fp","created_at":"now"}"#
      var status = 200
      let json: String
      switch (request.httpMethod, components.percentEncodedPath) {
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
