import Foundation

#if canImport(FoundationNetworking)
  import FoundationNetworking
#endif

extension OpenRouterClient {
  public func getUserActivity(
    date: String? = nil,
    apiKeyHash: String? = nil,
    userID: String? = nil,
    groupBy: String? = nil,
    workspaceID: String? = nil,
    options: RequestOptions? = nil
  ) async throws -> ActivityResponse {
    var queryItems: [URLQueryItem] = []
    if let date { queryItems.append(URLQueryItem(name: "date", value: date)) }
    if let apiKeyHash { queryItems.append(URLQueryItem(name: "api_key_hash", value: apiKeyHash)) }
    if let userID { queryItems.append(URLQueryItem(name: "user_id", value: userID)) }
    if let groupBy { queryItems.append(URLQueryItem(name: "group_by", value: groupBy)) }
    if let workspaceID { queryItems.append(URLQueryItem(name: "workspace_id", value: workspaceID)) }
    return try await transport.get(
      path: "activity",
      queryItems: queryItems,
      responseType: ActivityResponse.self,
      options: options
    )
  }

  public func getRankingsDaily(
    startDate: String? = nil,
    endDate: String? = nil,
    period: String? = nil,
    modality: String? = nil,
    contextBucket: String? = nil,
    category: String? = nil,
    languageType: String? = nil,
    options: RequestOptions? = nil
  ) async throws -> RankingsDailyResponse {
    var queryItems: [URLQueryItem] = []
    if let startDate { queryItems.append(URLQueryItem(name: "start_date", value: startDate)) }
    if let endDate { queryItems.append(URLQueryItem(name: "end_date", value: endDate)) }
    if let period { queryItems.append(URLQueryItem(name: "period", value: period)) }
    if let modality { queryItems.append(URLQueryItem(name: "modality", value: modality)) }
    if let contextBucket {
      queryItems.append(URLQueryItem(name: "context_bucket", value: contextBucket))
    }
    if let category { queryItems.append(URLQueryItem(name: "category", value: category)) }
    if let languageType {
      queryItems.append(URLQueryItem(name: "language_type", value: languageType))
    }
    return try await transport.get(
      path: "datasets/rankings-daily",
      queryItems: queryItems,
      responseType: RankingsDailyResponse.self,
      options: options
    )
  }

  /// Gets public app rankings for an inclusive UTC date window using any valid API key.
  /// The server resolves default dates and validates filter and pagination values.
  public func getAppRankings(
    category: String? = nil, subcategory: String? = nil, sort: String? = nil,
    startDate: String? = nil, endDate: String? = nil, limit: Int? = nil, offset: Int? = nil,
    options: RequestOptions? = nil
  ) async throws -> AppRankingsResponse {
    var queryItems: [URLQueryItem] = []
    if let category { queryItems.append(.init(name: "category", value: category)) }
    if let subcategory { queryItems.append(.init(name: "subcategory", value: subcategory)) }
    if let sort { queryItems.append(.init(name: "sort", value: sort)) }
    if let startDate { queryItems.append(.init(name: "start_date", value: startDate)) }
    if let endDate { queryItems.append(.init(name: "end_date", value: endDate)) }
    if let limit { queryItems.append(.init(name: "limit", value: String(limit))) }
    if let offset { queryItems.append(.init(name: "offset", value: String(offset))) }
    return try await transport.get(
      path: "datasets/app-rankings", queryItems: queryItems,
      responseType: AppRankingsResponse.self, options: options)
  }

  /// Gets published aggregate median session costs using any valid API key.
  /// The server applies default pagination and validates the supplied filters.
  public func getSessionCost(
    appSlug: String? = nil, model: String? = nil, turnRange: String? = nil,
    limit: Int? = nil, offset: Int? = nil, options: RequestOptions? = nil
  ) async throws -> SessionCostResponse {
    var queryItems: [URLQueryItem] = []
    if let appSlug { queryItems.append(.init(name: "app_slug", value: appSlug)) }
    if let model { queryItems.append(.init(name: "model", value: model)) }
    if let turnRange { queryItems.append(.init(name: "turn_range", value: turnRange)) }
    if let limit { queryItems.append(.init(name: "limit", value: String(limit))) }
    if let offset { queryItems.append(.init(name: "offset", value: String(offset))) }
    return try await transport.get(
      path: "datasets/session-cost", queryItems: queryItems,
      responseType: SessionCostResponse.self, options: options)
  }

  public var activity: ActivityResource { ActivityResource(client: self) }

  public var datasets: DatasetsResource { DatasetsResource(client: self) }

  public struct ActivityResource: Sendable {
    fileprivate let client: OpenRouterClient

    public func get(
      date: String? = nil,
      apiKeyHash: String? = nil,
      userID: String? = nil,
      groupBy: String? = nil,
      workspaceID: String? = nil,
      options: RequestOptions? = nil
    ) async throws -> ActivityResponse {
      try await client.getUserActivity(
        date: date,
        apiKeyHash: apiKeyHash,
        userID: userID,
        groupBy: groupBy,
        workspaceID: workspaceID,
        options: options
      )
    }
  }

  public struct DatasetsResource: Sendable {
    fileprivate let client: OpenRouterClient

    public func appRankings(
      category: String? = nil, subcategory: String? = nil, sort: String? = nil,
      startDate: String? = nil, endDate: String? = nil, limit: Int? = nil, offset: Int? = nil,
      options: RequestOptions? = nil
    ) async throws -> AppRankingsResponse {
      try await client.getAppRankings(
        category: category, subcategory: subcategory, sort: sort, startDate: startDate,
        endDate: endDate, limit: limit, offset: offset, options: options)
    }

    public func sessionCost(
      appSlug: String? = nil, model: String? = nil, turnRange: String? = nil,
      limit: Int? = nil, offset: Int? = nil, options: RequestOptions? = nil
    ) async throws -> SessionCostResponse {
      try await client.getSessionCost(
        appSlug: appSlug, model: model, turnRange: turnRange, limit: limit, offset: offset,
        options: options)
    }

    public func rankingsDaily(
      startDate: String? = nil,
      endDate: String? = nil,
      period: String? = nil,
      modality: String? = nil,
      contextBucket: String? = nil,
      category: String? = nil,
      languageType: String? = nil,
      options: RequestOptions? = nil
    ) async throws -> RankingsDailyResponse {
      try await client.getRankingsDaily(
        startDate: startDate, endDate: endDate, period: period, modality: modality,
        contextBucket: contextBucket, category: category, languageType: languageType,
        options: options)
    }
  }
}
