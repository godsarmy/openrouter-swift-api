import Foundation

/// Optional filters for the unified benchmark catalog. The server validates filter combinations.
public struct BenchmarkFilters: Sendable, Equatable {
  public var source: String?
  public var taskType: String?
  public var benchmarkType: String?
  public var includeRunConfig: Bool?
  public var searchEngine: String?
  public var searchSurface: String?
  public var arena: String?
  public var category: String?
  public var maxResults: Int?

  public init(
    source: String? = nil, taskType: String? = nil, benchmarkType: String? = nil,
    includeRunConfig: Bool? = nil, searchEngine: String? = nil, searchSurface: String? = nil,
    arena: String? = nil, category: String? = nil, maxResults: Int? = nil
  ) {
    self.source = source
    self.taskType = taskType
    self.benchmarkType = benchmarkType
    self.includeRunConfig = includeRunConfig
    self.searchEngine = searchEngine
    self.searchSurface = searchSurface
    self.arena = arena
    self.category = category
    self.maxResults = maxResults
  }

  var queryItems: [URLQueryItem] {
    let fields: [(String, String?)] = [
      ("source", source), ("task_type", taskType), ("benchmark_type", benchmarkType),
      ("include_run_config", includeRunConfig.map(String.init)), ("search_engine", searchEngine),
      ("search_surface", searchSurface), ("arena", arena), ("category", category),
      ("max_results", maxResults.map(String.init)),
    ]
    return fields.compactMap { name, value in
      value.map { URLQueryItem(name: name, value: $0) }
    }
  }
}

extension OpenRouterClient {
  /// Lists benchmark results using any valid OpenRouter API key.
  public func getBenchmarks(
    filters: BenchmarkFilters = .init(), options: RequestOptions? = nil
  ) async throws -> BenchmarksResponse {
    try await transport.get(
      path: "benchmarks", queryItems: filters.queryItems, responseType: BenchmarksResponse.self,
      options: options)
  }

  public var benchmarks: BenchmarksResource { BenchmarksResource(client: self) }

  public struct BenchmarksResource: Sendable {
    let client: OpenRouterClient

    public func list(
      filters: BenchmarkFilters = .init(), options: RequestOptions? = nil
    ) async throws -> BenchmarksResponse {
      try await client.getBenchmarks(filters: filters, options: options)
    }
  }
}
