extension OpenRouterClient {
  public func listPrivateProviders(options: RequestOptions? = nil) async throws
    -> ListPrivateProvidersResponse
  {
    try await transport.get(
      path: "private-providers", responseType: ListPrivateProvidersResponse.self, options: options)
  }

  public func createPrivateProvider(
    _ request: CreatePrivateProviderRequest, options: RequestOptions? = nil
  ) async throws -> PrivateProviderResponse {
    try await transport.post(
      path: "private-providers", requestBody: request,
      responseType: PrivateProviderResponse.self, options: options)
  }

  public func getPrivateProvider(slug: String, options: RequestOptions? = nil) async throws
    -> PrivateProviderResponse
  {
    try await transport.get(
      path: privateProviderPath(slug), responseType: PrivateProviderResponse.self, options: options)
  }

  public func updatePrivateProvider(
    slug: String, _ request: UpdatePrivateProviderRequest, options: RequestOptions? = nil
  ) async throws -> PrivateProviderResponse {
    try await transport.patch(
      path: privateProviderPath(slug), requestBody: request,
      responseType: PrivateProviderResponse.self, options: options)
  }

  /// Deletes the provider. OpenRouter returns HTTP 409 while private endpoints still use it.
  public func deletePrivateProvider(slug: String, options: RequestOptions? = nil) async throws
    -> DeletePrivateProviderResponse
  {
    try await transport.delete(
      path: privateProviderPath(slug), responseType: DeletePrivateProviderResponse.self,
      options: options)
  }

  private func privateProviderPath(_ slug: String) -> HTTPPath {
    .preEscaped("private-providers/\(escapePathSegment(slug))")
  }

  /// Manages organization-private providers using a management key.
  public var privateProviders: PrivateProvidersResource { PrivateProvidersResource(client: self) }

  public struct PrivateProvidersResource: Sendable {
    fileprivate let client: OpenRouterClient

    public func list(options: RequestOptions? = nil) async throws -> ListPrivateProvidersResponse {
      try await client.listPrivateProviders(options: options)
    }

    public func create(
      _ request: CreatePrivateProviderRequest, options: RequestOptions? = nil
    ) async throws -> PrivateProviderResponse {
      try await client.createPrivateProvider(request, options: options)
    }

    public func get(slug: String, options: RequestOptions? = nil) async throws
      -> PrivateProviderResponse
    {
      try await client.getPrivateProvider(slug: slug, options: options)
    }

    public func update(
      slug: String, _ request: UpdatePrivateProviderRequest, options: RequestOptions? = nil
    ) async throws -> PrivateProviderResponse {
      try await client.updatePrivateProvider(slug: slug, request, options: options)
    }

    public func delete(slug: String, options: RequestOptions? = nil) async throws
      -> DeletePrivateProviderResponse
    {
      try await client.deletePrivateProvider(slug: slug, options: options)
    }
  }
}
