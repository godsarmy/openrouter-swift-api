import Foundation
import OpenRouter
import XCTest

#if canImport(FoundationNetworking)
  import FoundationNetworking
#endif

final class OpenRouterTaskClassificationTests: XCTestCase {
  private func makeClient(key: String? = "classification-key") -> OpenRouterClient {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [TaskClassificationsURLProtocol.self]
    let session = URLSession(configuration: config)
    if let key { return OpenRouterClient(apiKey: key, session: session) }
    return OpenRouterClient(session: session)
  }

  func testEntryPointsWindowAndMarketShares() async throws {
    let client = makeClient()
    let defaultResult = try await client.getTaskClassifications()
    let explicitResult = try await client.classifications.getTaskClassifications(
      window: .sevenDays, options: .init(extraHeaders: ["X-Check-Window": "true"]))
    XCTAssertEqual(defaultResult, explicitResult)

    let data = explicitResult.data
    XCTAssertEqual(data.asOf, "2026-06-17")
    XCTAssertEqual(data.windowDays, 7)
    let item = try XCTUnwrap(data.classifications.first)
    XCTAssertEqual(item.tag, "code:general_impl")
    XCTAssertEqual(item.displayName, "Code Generation")
    XCTAssertEqual(item.macroCategory, "code")
    XCTAssertEqual(item.usageShare, 0.23)
    XCTAssertEqual(item.tokenShare, 0.31)
    XCTAssertEqual(item.categoryUsageShare, 0.51)
    XCTAssertEqual(item.categoryTokenShare, 0.48)
    let model = try XCTUnwrap(item.models.first)
    XCTAssertEqual(model.id, "openai/gpt-4.1-mini")
    XCTAssertEqual(model.tagUsageShare, 0.55)
    XCTAssertEqual(model.tagTokenShare, 0.75)
    let category = try XCTUnwrap(data.macroCategories.first)
    XCTAssertEqual(category.key, "code")
    XCTAssertEqual(category.label, "Code")
    XCTAssertEqual(category.usageShare, 0.45)
    XCTAssertEqual(category.tokenShare, 0.52)
  }

  func testEmptyResultsAndRequiredFields() throws {
    let decoder = JSONDecoder()
    let empty = Data(
      #"{"data":{"as_of":"2026-06-17","window_days":7,"classifications":[],"macro_categories":[]}}"#
        .utf8)
    let response = try decoder.decode(TaskClassificationResponse.self, from: empty)
    XCTAssertTrue(response.data.classifications.isEmpty)
    XCTAssertTrue(response.data.macroCategories.isEmpty)
    XCTAssertThrowsError(
      try decoder.decode(TaskClassificationResponse.self, from: Data(#"{"data":{}}"#.utf8)))
  }

  func testAPIErrorsAndMissingKey() async throws {
    let client = makeClient()
    for status in [400, 401, 429, 500] {
      var options = RequestOptions(extraHeaders: ["X-Status": String(status)])
      options.retries = RetryPolicy.none
      do {
        _ = try await client.getTaskClassifications(options: options)
        XCTFail("Expected API error")
      } catch let error as OpenRouterError {
        guard case .apiError(let actual, let code, let message, _) = error else {
          return XCTFail("Unexpected error: \(error)")
        }
        XCTAssertEqual(actual, status)
        XCTAssertEqual(code, status)
        XCTAssertEqual(message, "classification failure")
      }
    }
    do {
      _ = try await makeClient(key: nil).getTaskClassifications()
      XCTFail("Expected missing API key")
    } catch let error as OpenRouterError {
      guard case .missingAPIKey = error else { return XCTFail("Unexpected error: \(error)") }
    }
  }
}

private final class TaskClassificationsURLProtocol: URLProtocol {
  override class func canInit(with request: URLRequest) -> Bool { true }
  override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

  override func startLoading() {
    do {
      let url = try XCTUnwrap(request.url)
      XCTAssertEqual(url.path, "/api/v1/classifications/task")
      XCTAssertEqual(request.httpMethod, "GET")
      XCTAssertNil(request.httpBody)
      XCTAssertEqual(
        request.value(forHTTPHeaderField: "Authorization"), "Bearer classification-key")
      let explicitWindow = request.value(forHTTPHeaderField: "X-Check-Window") != nil
      XCTAssertEqual(url.query, explicitWindow ? "window=7d" : nil)
      let status = Int(request.value(forHTTPHeaderField: "X-Status") ?? "200")!
      let bytes: Data
      if status == 200 {
        let fixture = try XCTUnwrap(
          Bundle.module.url(forResource: "task-classifications", withExtension: "json"))
        bytes = try Data(contentsOf: fixture)
      } else {
        bytes = Data(#"{"error":{"code":\#(status),"message":"classification failure"}}"#.utf8)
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
