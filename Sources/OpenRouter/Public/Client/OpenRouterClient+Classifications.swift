import Foundation

extension OpenRouterClient {
  /// Gets sampled task market shares using any valid OpenRouter API key.
  /// Omitting the window uses the server's trailing seven-day default.
  public func getTaskClassifications(
    window: TaskClassificationWindow? = nil, options: RequestOptions? = nil
  ) async throws -> TaskClassificationResponse {
    let queryItems = window.map { [URLQueryItem(name: "window", value: $0.rawValue)] } ?? []
    return try await transport.get(
      path: "classifications/task", queryItems: queryItems,
      responseType: TaskClassificationResponse.self, options: options)
  }

  public var classifications: ClassificationsResource { ClassificationsResource(client: self) }

  public struct ClassificationsResource: Sendable {
    let client: OpenRouterClient

    public func getTaskClassifications(
      window: TaskClassificationWindow? = nil, options: RequestOptions? = nil
    ) async throws -> TaskClassificationResponse {
      try await client.getTaskClassifications(window: window, options: options)
    }
  }
}
