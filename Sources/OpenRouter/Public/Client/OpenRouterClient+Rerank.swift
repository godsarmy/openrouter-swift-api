import Foundation

#if canImport(FoundationNetworking)
  import FoundationNetworking
#endif

extension OpenRouterClient {
  public func createRerank(_ request: RerankRequest, options: RequestOptions? = nil) async throws
    -> RerankResponse
  {
    try await transport.post(
      path: "rerank", requestBody: request, responseType: RerankResponse.self, options: options)
  }

  public func listRerankModels(
    offset: Int? = nil, limit: Int? = nil, options: RequestOptions? = nil
  ) async throws -> RerankModelsResponse {
    var queryItems: [URLQueryItem] = []
    if let offset { queryItems.append(.init(name: "offset", value: String(offset))) }
    if let limit { queryItems.append(.init(name: "limit", value: String(limit))) }
    return try await transport.get(
      path: "rerank/models", queryItems: queryItems,
      responseType: RerankModelsResponse.self, options: options)
  }

  public var rerank: RerankResource { RerankResource(client: self) }

  public struct RerankResource: Sendable {
    fileprivate let client: OpenRouterClient
    public func listModels(
      offset: Int? = nil, limit: Int? = nil, options: RequestOptions? = nil
    ) async throws -> RerankModelsResponse {
      try await client.listRerankModels(offset: offset, limit: limit, options: options)
    }

    public func create(_ request: RerankRequest, options: RequestOptions? = nil) async throws
      -> RerankResponse
    { try await client.createRerank(request, options: options) }
  }
}
