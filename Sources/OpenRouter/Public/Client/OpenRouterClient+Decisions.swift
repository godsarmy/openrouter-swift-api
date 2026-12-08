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
    var alphaOptions = options ?? RequestOptions()
    let base = alphaOptions.baseURL ?? configuration.baseURL
    guard var components = URLComponents(url: base, resolvingAgainstBaseURL: false) else {
      throw OpenRouterError.invalidURL("alpha Decisions base URL")
    }
    var path = components.percentEncodedPath
    while path.hasSuffix("/") { path.removeLast() }
    guard path.hasSuffix("/v1") else {
      throw OpenRouterError.invalidURL("alpha Decisions requires an API base ending in /v1")
    }
    components.percentEncodedPath = String(path.dropLast(3))
    guard let alphaBase = components.url else {
      throw OpenRouterError.invalidURL("alpha Decisions base URL")
    }
    alphaOptions.baseURL = alphaBase
    return try await transport.post(
      path: "alpha/decisions", requestBody: request,
      responseType: DecisionsResponse.self, options: alphaOptions)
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
