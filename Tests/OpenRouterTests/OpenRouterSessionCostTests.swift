import Foundation
import OpenRouter
import XCTest

#if canImport(FoundationNetworking)
  import FoundationNetworking
#endif

final class OpenRouterSessionCostTests: XCTestCase {
  private func makeClient(key: String? = "session-cost-key") -> OpenRouterClient {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [SessionCostURLProtocol.self]
    let session = URLSession(configuration: config)
    if let key { return OpenRouterClient(apiKey: key, session: session) }
    return OpenRouterClient(session: session)
  }

  func testEntryPointsFiltersAndAggregateCosts() async throws {
    let client = makeClient()
    let unfiltered = try await client.getSessionCost()
    let filtered = try await client.datasets.sessionCost(
      appSlug: "hermes-agent", model: "example/example-model", turnRange: "10-49-turns",
      limit: 10, offset: 0, options: .init(extraHeaders: ["X-Check-Filters": "true"]))
    XCTAssertEqual(unfiltered, filtered)
    let row = try XCTUnwrap(filtered.data.first)
    XCTAssertEqual(row.appSlug, "hermes-agent")
    XCTAssertEqual(row.appName, "Hermes Agent")
    XCTAssertEqual(row.modelPermaslug, "example/example-model")
    XCTAssertEqual(row.turnRange, "10-49-turns")
    XCTAssertEqual(row.medianSessionCostUSD, 1.74)
    XCTAssertEqual(filtered.meta.windowDays, 30)
    XCTAssertEqual(filtered.meta.windowEndDate, "2026-05-11")
    XCTAssertEqual(filtered.meta.asOf, "2026-05-12T02:00:00Z")
    XCTAssertEqual(filtered.meta.version, "v1")
  }

  func testNullSnapshotAndRequiredFields() throws {
    let decoder = JSONDecoder()
    let empty = Data(
      #"{"data":[],"meta":{"as_of":"2026-05-12T02:00:00Z","version":"v1","window_days":null,"window_end_date":null}}"#
        .utf8)
    let response = try decoder.decode(SessionCostResponse.self, from: empty)
    XCTAssertTrue(response.data.isEmpty)
    XCTAssertNil(response.meta.windowDays)
    XCTAssertNil(response.meta.windowEndDate)
    XCTAssertEqual(
      try decoder.decode(SessionCostResponse.self, from: JSONEncoder().encode(response)), response)
    let missingWindow = Data(
      #"{"data":[],"meta":{"as_of":"2026-05-12T02:00:00Z","version":"v1","window_end_date":null}}"#
        .utf8)
    XCTAssertThrowsError(try decoder.decode(SessionCostResponse.self, from: missingWindow))
  }

  func testAPIErrorsAndMissingKey() async throws {
    let client = makeClient()
    for status in [400, 401, 429, 500] {
      var options = RequestOptions(extraHeaders: ["X-Status": String(status)])
      options.retries = RetryPolicy.none
      do {
        _ = try await client.getSessionCost(options: options)
        XCTFail("Expected API error")
      } catch let error as OpenRouterError {
        guard case .apiError(let actual, let code, let message, _) = error else {
          return XCTFail("Unexpected error: \(error)")
        }
        XCTAssertEqual(actual, status)
        XCTAssertEqual(code, status)
        XCTAssertEqual(message, "session cost failure")
      }
    }
    do {
      _ = try await makeClient(key: nil).getSessionCost()
      XCTFail("Expected missing API key")
    } catch let error as OpenRouterError {
      guard case .missingAPIKey = error else { return XCTFail("Unexpected error: \(error)") }
    }
  }
}

private final class SessionCostURLProtocol: URLProtocol {
  override class func canInit(with request: URLRequest) -> Bool { true }
  override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

  override func startLoading() {
    do {
      let url = try XCTUnwrap(request.url)
      XCTAssertEqual(url.path, "/api/v1/datasets/session-cost")
      XCTAssertEqual(request.httpMethod, "GET")
      XCTAssertNil(request.httpBody)
      XCTAssertEqual(
        request.value(forHTTPHeaderField: "Authorization"), "Bearer session-cost-key")
      let filtered = request.value(forHTTPHeaderField: "X-Check-Filters") != nil
      if filtered {
        let items = try XCTUnwrap(
          URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems)
        XCTAssertEqual(items.count, 5)
        XCTAssertEqual(
          Set(items),
          Set([
            .init(name: "app_slug", value: "hermes-agent"),
            .init(name: "model", value: "example/example-model"),
            .init(name: "turn_range", value: "10-49-turns"), .init(name: "limit", value: "10"),
            .init(name: "offset", value: "0"),
          ]))
      } else {
        XCTAssertNil(url.query)
      }
      let status = Int(request.value(forHTTPHeaderField: "X-Status") ?? "200")!
      let bytes: Data
      if status == 200 {
        let fixture = try XCTUnwrap(
          Bundle.module.url(forResource: "session-cost", withExtension: "json"))
        bytes = try Data(contentsOf: fixture)
      } else {
        bytes = Data(#"{"error":{"code":\#(status),"message":"session cost failure"}}"#.utf8)
      }
      let response = try XCTUnwrap(
        HTTPURLResponse(
          url: url, statusCode: status, httpVersion: nil,
          headerFields: ["Content-Type": "application/json"]))
      client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
      client?.urlProtocol(self, didLoad: bytes)
      client?.urlProtocolDidFinishLoading(self)
    } catch { client?.urlProtocol(self, didFailWithError: error) }
  }

  override func stopLoading() {}
}
