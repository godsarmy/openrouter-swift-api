import Foundation
import OpenRouter
import XCTest

#if canImport(FoundationNetworking)
  import FoundationNetworking
#endif

final class OpenRouterBenchmarksTests: XCTestCase {
  private func makeClient(key: String? = "benchmark-key") -> OpenRouterClient {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [BenchmarksURLProtocol.self]
    let session = URLSession(configuration: configuration)
    if let key { return OpenRouterClient(apiKey: key, session: session) }
    return OpenRouterClient(session: session)
  }

  func testBothEntryPointsAndMixedResults() async throws {
    let client = makeClient()
    let unfiltered = try await client.getBenchmarks()
    let filtered = try await client.benchmarks.list(
      filters: .init(
        source: "openrouter", taskType: "search", benchmarkType: "search_widesearch",
        includeRunConfig: false, searchEngine: "example & co", searchSurface: "server-tool",
        arena: "models", category: "a/b?c=d", maxResults: 5),
      options: .init(extraHeaders: ["X-Check-Filters": "true"]))
    XCTAssertEqual(unfiltered, filtered)
    XCTAssertEqual(filtered.meta.modelCount, 3)
    XCTAssertNil(filtered.meta.citation)
    guard filtered.data.count == 4,
      case .artificialAnalysis(let analysis) = filtered.data[0],
      case .designArena(let arena) = filtered.data[1],
      case .openRouter(let evaluation) = filtered.data[2],
      case .search(let search) = filtered.data[3]
    else {
      return XCTFail("Expected four benchmark result shapes")
    }
    XCTAssertNil(analysis.codingIndex)
    XCTAssertEqual(analysis.pricing?.prompt, "0.0000025")
    XCTAssertEqual(arena.elo, 1423)
    XCTAssertEqual(arena.tournamentStats.total, 27)
    XCTAssertEqual(evaluation.benchmarkType, "gpqa_diamond")
    XCTAssertEqual(evaluation.totalTasks, 300)
    XCTAssertEqual(search.primaryMetric, "f1_by_item")
    XCTAssertEqual(search.avgLatencyPerTaskMS, 1250.5)
    XCTAssertEqual(search.runConfig?.maxAgentTurns, 25)
    XCTAssertNil(search.runConfig?.temperature)
  }

  func testUnknownSourceAndMalformedKnownResult() throws {
    let decoder = JSONDecoder()
    let result = try decoder.decode(
      BenchmarkResult.self, from: Data(#"{"source":"future","score":0.5}"#.utf8))
    XCTAssertEqual(result, .unknown(["source": .string("future"), "score": .number(0.5)]))
    XCTAssertEqual(
      try decoder.decode(BenchmarkResult.self, from: JSONEncoder().encode(result)), result)
    XCTAssertThrowsError(
      try decoder.decode(
        BenchmarkResult.self,
        from: Data(#"{"source":"openrouter","benchmark_type":"search_hle"}"#.utf8)))
  }

  func testErrorsAndMissingKey() async throws {
    let client = makeClient()
    for status in [400, 401, 429, 500] {
      var options = RequestOptions(extraHeaders: ["X-Status": String(status)])
      options.retries = RetryPolicy.none
      do {
        _ = try await client.getBenchmarks(options: options)
        XCTFail("Expected API error")
      } catch let error as OpenRouterError {
        guard case .apiError(let actual, let code, let message, _) = error else {
          return XCTFail("Unexpected error: \(error)")
        }
        XCTAssertEqual(actual, status)
        XCTAssertEqual(code, status)
        XCTAssertEqual(message, "benchmark failure")
      }
    }
    do {
      _ = try await makeClient(key: nil).getBenchmarks()
      XCTFail("Expected missing API key")
    } catch let error as OpenRouterError {
      guard case .missingAPIKey = error else { return XCTFail("Unexpected error: \(error)") }
    }
  }
}

private final class BenchmarksURLProtocol: URLProtocol {
  override class func canInit(with request: URLRequest) -> Bool { true }
  override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

  override func startLoading() {
    do {
      let url = try XCTUnwrap(request.url)
      XCTAssertEqual(url.path, "/api/v1/benchmarks")
      XCTAssertEqual(request.httpMethod, "GET")
      XCTAssertNil(request.httpBody)
      XCTAssertEqual(request.value(forHTTPHeaderField: "Authorization"), "Bearer benchmark-key")
      if request.value(forHTTPHeaderField: "X-Check-Filters") != nil {
        let items = try XCTUnwrap(
          URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems)
        XCTAssertEqual(
          Set(items),
          Set([
            .init(name: "source", value: "openrouter"), .init(name: "task_type", value: "search"),
            .init(name: "benchmark_type", value: "search_widesearch"),
            .init(name: "include_run_config", value: "false"),
            .init(name: "search_engine", value: "example & co"),
            .init(name: "search_surface", value: "server-tool"),
            .init(name: "arena", value: "models"),
            .init(name: "category", value: "a/b?c=d"), .init(name: "max_results", value: "5"),
          ]))
        XCTAssertEqual(items.count, 9)
      } else {
        XCTAssertNil(url.query)
      }
      let status = Int(request.value(forHTTPHeaderField: "X-Status") ?? "200")!
      let bytes: Data
      if status == 200 {
        bytes = try Data(
          contentsOf: XCTUnwrap(Bundle.module.url(forResource: "benchmarks", withExtension: "json"))
        )
      } else {
        bytes = Data(#"{"error":{"code":\#(status),"message":"benchmark failure"}}"#.utf8)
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
