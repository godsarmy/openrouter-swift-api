import Foundation
import OpenRouter
import XCTest

#if canImport(FoundationNetworking)
  import FoundationNetworking
#endif

private let summary =
  #""id":"draft-id","status":"draft","model_permaslug":"vendor/model","model_slug":null,"model_name":null,"provider_name":"Vendor""#
private let managed =
  "{\(summary)," + #""created_at":"now","declared_region":null,"declared_zdr":false}"#
private let detail =
  "{\(summary),"
  + #""provider_slug":"vendor","base_url":null,"upstream_model_id":"model","declared_region":null,"declared_zdr":false,"pricing":{"prompt":"0.000000020","completion":"0.001","cache_read":"0.0001"},"tested_parameters":["tools"],"declared_parameters":["tool_choice"],"settings":{"context_length":null,"inputs":{"audio":false}}}"#
private let validation =
  #"{"passed":false,"checks":[{"name":"stream","passed":false,"reason":"invalid_stream"}],"parameters":[{"parameter":"tools","supported":true}]}"#

final class OpenRouterPrivateEndpointTests: XCTestCase {
  func testLifecycle() async throws {
    let client = client().privateEndpoints
    let id = "a/b?#%雪"
    let listed = try await client.list()
    XCTAssertEqual(listed.data.first?.id, "draft-id")

    let got = try await client.get(id: id)
    XCTAssertEqual(got.data.pricing.prompt, "0.000000020")
    XCTAssertEqual(got.data.pricing.cacheRead, "0.0001")
    XCTAssertEqual(got.data.settings?.contextLength, .null)
    XCTAssertEqual(got.data.settings?.inputs?.audio, .value(false))
    XCTAssertEqual(got.data.testedParameters, ["tools"])

    let created = try await client.create(
      .init(
        modelPermaslug: "vendor/model", providerSlug: "vendor", upstreamModelID: "model",
        activate: .init(workspaceID: "workspace")),
      options: .init(extraHeaders: ["Idempotency-Key": "stable-create"]))
    XCTAssertEqual(created.data.declaredZDR, false)

    let updated = try await client.update(
      id: id,
      .init(
        declaredZDR: .value(false), declaredRegion: .null,
        declaredParameters: [], settings: .init(contextLength: .null)))
    XCTAssertEqual(updated.data.declaredParameters, ["tool_choice"])

    let priced = try await client.updatePricing(
      id: id, .init(prompt: "0.000000020", completion: "0.001"))
    XCTAssertEqual(priced.data.id, "draft-id")

    let validated = try await client.validate(id: id, .init(workspaceID: "workspace"))
    XCTAssertFalse(validated.data.passed)
    XCTAssertEqual(validated.data.checks.first?.reason, "invalid_stream")
    XCTAssertEqual(validated.data.parameters?.first?.supported, true)

    let activated = try await client.activate(id: id)
    let disabled = try await client.disable(id: id)
    let enabled = try await client.enable(id: id)
    XCTAssertEqual(activated.data.status, "active")
    XCTAssertEqual(disabled.data.status, "disabled")
    XCTAssertEqual(enabled.data.status, "active")

    let deleted = try await client.delete(id: id, draftOnly: true)
    XCTAssertEqual(deleted.data.id, "draft-id")
  }

  func testCreateFailuresPreserveDraftAndGenericErrors() async throws {
    for scenario in ["draft", "no-validation", "idempotency", "forbidden"] {
      do {
        _ = try await client().createPrivateEndpoint(
          .init(modelPermaslug: "vendor/model", providerSlug: "vendor", upstreamModelID: "model"),
          options: .init(extraHeaders: ["X-Scenario": scenario]))
        XCTFail("Expected API error")
      } catch let error as OpenRouterError {
        XCTAssertEqual(error.statusCode, scenario == "forbidden" ? 403 : 422)
        switch scenario {
        case "draft":
          XCTAssertEqual(error.privateEndpointValidationFailure?.endpoint.id, "draft-id")
          XCTAssertEqual(error.privateEndpointValidationFailure?.validation?.passed, false)
        case "no-validation":
          XCTAssertEqual(error.privateEndpointValidationFailure?.endpoint.id, "draft-id")
          XCTAssertNil(error.privateEndpointValidationFailure?.validation)
        default:
          XCTAssertNil(error.privateEndpointValidationFailure)
        }
      }
    }
  }

  func testMissingKey() async throws {
    do {
      _ = try await client(key: nil).privateEndpoints.list()
      XCTFail("Expected missing key")
    } catch let error as OpenRouterError {
      XCTAssertEqual(error, .missingAPIKey)
    }
  }

  func testPrivateProviderLifecycle() async throws {
    let providers = client().privateProviders
    let slug = "a/b?#%雪"
    let listed = try await providers.list()
    XCTAssertEqual(listed.data.first?.slug, "acme")
    XCTAssertNil(listed.data.first?.baseURL)

    let created = try await providers.create(.init(name: "Acme"))
    XCTAssertEqual(created.data.name, "Acme")
    let fetched = try await providers.get(slug: slug)
    XCTAssertEqual(fetched.data.slug, "acme")
    let updated = try await providers.update(
      slug: slug, .init(displayName: "Acme Inference", baseURL: "https://inference.example.com/v1"))
    XCTAssertEqual(updated.data.displayName, "Acme Inference")
    XCTAssertEqual(updated.data.baseURL, "https://inference.example.com/v1")
    let deleted = try await providers.delete(slug: slug)
    XCTAssertEqual(deleted.data.slug, "acme")

    do {
      _ = try await providers.delete(slug: "in-use")
      XCTFail("Expected a conflict")
    } catch let error as OpenRouterError {
      XCTAssertEqual(error.statusCode, 409)
    }
    do {
      _ = try await client(key: nil).privateProviders.list()
      XCTFail("Expected a missing management key")
    } catch let error as OpenRouterError {
      XCTAssertEqual(error, .missingAPIKey)
    }
  }

  private func client(key: String? = "management-key") -> OpenRouterClient {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [PrivateEndpointOfflineProtocol.self]
    let session = URLSession(configuration: config)
    return key.map { OpenRouterClient(apiKey: $0, session: session) }
      ?? OpenRouterClient(session: session)
  }
}

private final class PrivateEndpointOfflineProtocol: URLProtocol {
  override class func canInit(with request: URLRequest) -> Bool { true }
  override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

  override func startLoading() {
    do {
      let url = try XCTUnwrap(request.url)
      let components = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))
      XCTAssertEqual(request.value(forHTTPHeaderField: "Authorization"), "Bearer management-key")
      let root = "/api/v1/private-endpoints"
      let item = root + "/a%2Fb%3F%23%25%E9%9B%AA"
      let path = components.percentEncodedPath
      let body = try requestBody()
      let status: Int
      let json: String
      if path.hasPrefix("/api/v1/private-providers") {
        XCTAssertNil(components.query)
        (status, json) = try providerResponse(path: path, body: body)
      } else if let scenario = request.value(forHTTPHeaderField: "X-Scenario") {
        status = scenario == "forbidden" ? 403 : 422
        let error = #""error":{"code":\#(status),"message":"Request failed"}"#
        if scenario == "draft" || scenario == "no-validation" {
          let checks = scenario == "draft" ? validation : "null"
          json = "{\(error),\"data\":{\"endpoint\":\(managed),\"validation\":\(checks)}}"
        } else {
          json = "{\(error)}"
        }
      } else {
        XCTAssertEqual(
          components.percentEncodedQuery, request.httpMethod == "DELETE" ? "draft_only=true" : nil)
        status = path == root && request.httpMethod == "POST" ? 201 : 200
        switch (request.httpMethod, path) {
        case ("GET", root):
          json = "{\"data\":[\(managed)]}"
        case ("GET", item):
          json = "{\"data\":\(detail)}"
        case ("POST", root):
          XCTAssertEqual(request.value(forHTTPHeaderField: "Idempotency-Key"), "stable-create")
          XCTAssertEqual(
            body as NSDictionary,
            [
              "model_permaslug": "vendor/model", "provider_slug": "vendor",
              "upstream_model_id": "model", "activate": ["workspace_id": "workspace"],
            ] as NSDictionary)
          json = "{\"data\":\(managed)}"
        case ("PATCH", item):
          if let pricing = body["pricing"] as? [String: String] {
            XCTAssertEqual(body.count, 1)
            XCTAssertEqual(pricing, ["prompt": "0.000000020", "completion": "0.001"])
          } else {
            XCTAssertEqual(
              body as NSDictionary,
              [
                "declared_zdr": false, "declared_region": NSNull(),
                "declared_parameters": [String](), "settings": ["context_length": NSNull()],
              ] as NSDictionary)
          }
          json = "{\"data\":\(detail)}"
        case ("POST", item + "/validate"):
          XCTAssertEqual(body as? [String: String], ["workspace_id": "workspace"])
          json = "{\"data\":\(validation)}"
        case ("POST", item + "/activate"), ("POST", item + "/disable"), ("POST", item + "/enable"):
          XCTAssertNil(request.httpBody)
          XCTAssertNil(request.httpBodyStream)
          let targetStatus = path.hasSuffix("/disable") ? "disabled" : "active"
          json =
            "{\"data\":\(managed.replacingOccurrences(of: #""status":"draft""#, with: #""status":"\#(targetStatus)""#))}"
        case ("DELETE", item):
          json = #"{"data":{"id":"draft-id"}}"#
        default:
          XCTFail("Unexpected request \(request)")
          throw URLError(.badURL)
        }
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

  private func providerResponse(path: String, body: [String: Any]) throws -> (Int, String) {
    let root = "/api/v1/private-providers"
    let item = root + "/a%2Fb%3F%23%25%E9%9B%AA"
    let provider =
      #"{"name":"Acme","slug":"acme","display_name":"Acme","base_url":null,"created_at":"now"}"#
    switch (request.httpMethod, path) {
    case ("GET", root):
      return (200, #"{"data":[\#(provider)]}"#)
    case ("POST", root):
      XCTAssertEqual(body as? [String: String], ["name": "Acme"])
      return (201, #"{"data":\#(provider)}"#)
    case ("GET", item):
      return (200, #"{"data":\#(provider)}"#)
    case ("PATCH", item):
      XCTAssertEqual(
        body as? [String: String],
        [
          "display_name": "Acme Inference", "base_url": "https://inference.example.com/v1",
        ])
      return (
        200,
        #"{"data":{"name":"Acme","slug":"acme","display_name":"Acme Inference","base_url":"https://inference.example.com/v1","created_at":"now"}}"#
      )
    case ("DELETE", item):
      XCTAssertTrue(body.isEmpty)
      return (200, #"{"data":{"slug":"acme"}}"#)
    case ("DELETE", root + "/in-use"):
      return (409, #"{"error":{"code":409,"message":"Provider still in use"}}"#)
    default:
      XCTFail("Unexpected private provider request")
      throw URLError(.badURL)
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
    if data.isEmpty { return [:] }
    return try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
  }

  override func stopLoading() {}
}
