import Foundation

extension OpenRouterClient {
  public func createSystemOne(
    _ request: DecisionsRequest, options: RequestOptions? = nil
  ) async throws -> DecisionsResponse {
    try await transport.post(
      path: "systemone", requestBody: request, responseType: DecisionsResponse.self,
      options: options)
  }

  /// Submits a request to the alpha API. Custom API bases must end in /v1.
  public func createAlphaDecision(
    _ request: DecisionsRequest, options: RequestOptions? = nil
  ) async throws -> DecisionsResponse {
    try await transport.post(
      path: "alpha/decisions", requestBody: request,
      responseType: DecisionsResponse.self, options: alphaRequestOptions(options))
  }

  /// Submits a typed extraction request. Custom API bases must end in /v1.
  public func createAlphaExtraction(
    _ request: ExtractionsRequest, options: RequestOptions? = nil
  ) async throws -> ExtractionsResponse {
    try await transport.post(
      path: "alpha/extractions", requestBody: request,
      responseType: ExtractionsResponse.self,
      options: alphaRequestOptions(options, operation: "Extractions"))
  }

  private func alphaRequestOptions(
    _ options: RequestOptions?, operation: String = "Decisions"
  ) throws -> RequestOptions {
    var alphaOptions = options ?? RequestOptions()
    let base = alphaOptions.baseURL ?? configuration.baseURL
    guard var components = URLComponents(url: base, resolvingAgainstBaseURL: false) else {
      throw OpenRouterError.invalidURL("alpha \(operation) base URL")
    }
    var path = components.percentEncodedPath
    while path.hasSuffix("/") { path.removeLast() }
    guard path.hasSuffix("/v1") else {
      throw OpenRouterError.invalidURL("alpha \(operation) requires an API base ending in /v1")
    }
    components.percentEncodedPath = String(path.dropLast(3))
    guard let alphaBase = components.url else {
      throw OpenRouterError.invalidURL("alpha \(operation) base URL")
    }
    alphaOptions.baseURL = alphaBase
    return alphaOptions
  }

  public var systemOne: SystemOneResource { SystemOneResource(client: self) }
  public var alpha: AlphaResource { AlphaResource(client: self) }

  public struct SystemOneResource: Sendable {
    fileprivate let client: OpenRouterClient

    public func create(
      _ request: DecisionsRequest, options: RequestOptions? = nil
    ) async throws -> DecisionsResponse {
      try await client.createSystemOne(request, options: options)
    }
  }

  public struct AlphaResource: Sendable {
    fileprivate let client: OpenRouterClient

    public var decisions: DecisionsResource { DecisionsResource(client: client) }

    public var extractions: ExtractionsResource { ExtractionsResource(client: client) }

    public struct ExtractionsResource: Sendable {
      fileprivate let client: OpenRouterClient

      public func create(
        _ request: ExtractionsRequest, options: RequestOptions? = nil
      ) async throws -> ExtractionsResponse {
        try await client.createAlphaExtraction(request, options: options)
      }
    }

    public struct DecisionsResource: Sendable {
      fileprivate let client: OpenRouterClient

      public func create(
        _ request: DecisionsRequest, options: RequestOptions? = nil
      ) async throws -> DecisionsResponse {
        try await client.createAlphaDecision(request, options: options)
      }
    }
  }
}
