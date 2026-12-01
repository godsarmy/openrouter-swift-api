import Foundation
import OpenRouter
import XCTest

#if canImport(FoundationNetworking)
  import FoundationNetworking
#endif

final class OpenRouterAppRankingsTests: XCTestCase {
  private func makeClient(key: String? = "app-rankings-key") -> OpenRouterClient {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [AppRankingsURLProtocol.self]
    let session = URLSession(configuration: config)
    if let key { return OpenRouterClient(apiKey: key, session: session) }
    return OpenRouterClient(session: session)
  }

  func testEntryPointsFiltersAndPreciseCounts() async throws {
    let client = makeClient()
    let unfiltered = try await client.getAppRankings()
    XCTAssertEqual(unfiltered.data.first?.rank, 1)

    let page = try await client.datasets.appRankings(
      category: "coding", subcategory: "cli-agent", sort: "trending",
      startDate: "2026-04-12", endDate: "2026-05-11", limit: 1, offset: 50,
      options: .init(extraHeaders: ["X-Check-Filters": "true"]))
    let app = try XCTUnwrap(page.data.first)
    XCTAssertEqual(page.data.count, 1)
    XCTAssertEqual(app.rank, 51)
    XCTAssertEqual(app.appID, 12345)
    XCTAssertEqual(app.appName, "Example App")
    XCTAssertEqual(app.totalTokens, "18446744073709551615")
    XCTAssertEqual(app.totalRequests, 9_007_199_254_740_993)
    XCTAssertEqual(page.meta.startDate, "2026-04-12")
    XCTAssertEqual(page.meta.endDate, "2026-05-11")
    XCTAssertEqual(page.meta.asOf, "2026-05-12T02:00:00Z")
    XCTAssertEqual(page.meta.version, "v1")
  }

  func testEmptyPageAndMissingMetadata() throws {
    let decoder = JSONDecoder()
    let empty = Data(
      #"{"data":[],"meta":{"as_of":"2026-05-12T02:00:00Z","start_date":"2026-04-12","end_date":"2026-05-11","version":"v1"}}"#
        .utf8)
    XCTAssertTrue(try decoder.decode(AppRankingsResponse.self, from: empty).data.isEmpty)
    XCTAssertThrowsError(
      try decoder.decode(AppRankingsResponse.self, from: Data(#"{"data":[]}"#.utf8)))
  }

  func testAPIErrorsAndMissingKey() async throws {
    let client = makeClient()
    for status in [400, 401, 429, 500] {
      var options = RequestOptions(extraHeaders: ["X-Status": String(status)])
      options.retries = RetryPolicy.none
      do {
        _ = try await client.getAppRankings(options: options)
        XCTFail("Expected API error")
      } catch let error as OpenRouterError {
        guard case .apiError(let actual, let code, let message, _) = error else {
          return XCTFail("Unexpected error: \(error)")
        }
        XCTAssertEqual(actual, status)
        XCTAssertEqual(code, status)
        XCTAssertEqual(message, "rankings failure")
      }
    }
    do {
      _ = try await makeClient(key: nil).getAppRankings()
      XCTFail("Expected missing API key")
    } catch let error as OpenRouterError {
      guard case .missingAPIKey = error else { return XCTFail("Unexpected error: \(error)") }
    }
  }
}

private final class AppRankingsURLProtocol: URLProtocol {
  override class func canInit(with request: URLRequest) -> Bool { true }
  override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

  override func startLoading() {
    do {
      let url = try XCTUnwrap(request.url)
      XCTAssertEqual(url.path, "/api/v1/datasets/app-rankings")
      XCTAssertEqual(request.httpMethod, "GET")
      XCTAssertNil(request.httpBody)
      XCTAssertEqual(
        request.value(forHTTPHeaderField: "Authorization"), "Bearer app-rankings-key")
      let filtered = request.value(forHTTPHeaderField: "X-Check-Filters") != nil
      if filtered {
        let items = try XCTUnwrap(
          URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems)
        XCTAssertEqual(items.count, 7)
        XCTAssertEqual(
          Set(items),
          Set([
            .init(name: "category", value: "coding"),
            .init(name: "subcategory", value: "cli-agent"),
            .init(name: "sort", value: "trending"), .init(name: "start_date", value: "2026-04-12"),
            .init(name: "end_date", value: "2026-05-11"), .init(name: "limit", value: "1"),
            .init(name: "offset", value: "50"),
          ]))
      } else {
        XCTAssertNil(url.query)
      }
      let status = Int(request.value(forHTTPHeaderField: "X-Status") ?? "200")!
      let bytes: Data
      if status == 200 {
        let fixture = try XCTUnwrap(
          Bundle.module.url(
            forResource: filtered ? "app-rankings-page" : "app-rankings", withExtension: "json"))
        bytes = try Data(contentsOf: fixture)
      } else {
        bytes = Data(#"{"error":{"code":\#(status),"message":"rankings failure"}}"#.utf8)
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
