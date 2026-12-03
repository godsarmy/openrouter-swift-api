import Foundation

extension OpenRouterClient {
  public func listPrivateEndpoints(
    options: RequestOptions? = nil
  ) async throws -> ListPrivateEndpointsResponse {
    try await transport.get(
      path: "private-endpoints", responseType: ListPrivateEndpointsResponse.self, options: options)
  }

  public func getPrivateEndpoint(
    id: String, options: RequestOptions? = nil
  ) async throws -> PrivateEndpointResponse {
    try await transport.get(
      path: privateEndpointPath(id), responseType: PrivateEndpointResponse.self, options: options)
  }

  public func createPrivateEndpoint(
    _ request: CreatePrivateEndpointRequest, options: RequestOptions? = nil
  ) async throws -> ManagedPrivateEndpointResponse {
    try await transport.post(
      path: "private-endpoints", requestBody: request,
      responseType: ManagedPrivateEndpointResponse.self, options: options)
  }

  public func updatePrivateEndpoint(
    id: String, _ request: UpdatePrivateEndpointRequest, options: RequestOptions? = nil
  ) async throws -> PrivateEndpointResponse {
    try await transport.patch(
      path: privateEndpointPath(id), requestBody: request,
      responseType: PrivateEndpointResponse.self, options: options)
  }

  public func deletePrivateEndpoint(
    id: String, draftOnly: Bool? = nil, options: RequestOptions? = nil
  ) async throws -> DeletePrivateEndpointResponse {
    let queryItems = draftOnly.map { [URLQueryItem(name: "draft_only", value: String($0))] } ?? []
    return try await transport.delete(
      path: privateEndpointPath(id), queryItems: queryItems,
      responseType: DeletePrivateEndpointResponse.self, options: options)
  }

  public func activatePrivateEndpoint(
    id: String, options: RequestOptions? = nil
  ) async throws -> ManagedPrivateEndpointResponse {
    try await transport.post(
      path: privateEndpointPath(id, action: "activate"),
      responseType: ManagedPrivateEndpointResponse.self, options: options)
  }

  public func disablePrivateEndpoint(
    id: String, options: RequestOptions? = nil
  ) async throws -> ManagedPrivateEndpointResponse {
    try await transport.post(
      path: privateEndpointPath(id, action: "disable"),
      responseType: ManagedPrivateEndpointResponse.self, options: options)
  }

  public func enablePrivateEndpoint(
    id: String, options: RequestOptions? = nil
  ) async throws -> ManagedPrivateEndpointResponse {
    try await transport.post(
      path: privateEndpointPath(id, action: "enable"),
      responseType: ManagedPrivateEndpointResponse.self, options: options)
  }

  public func validatePrivateEndpoint(
    id: String, _ request: ValidatePrivateEndpointRequest, options: RequestOptions? = nil
  ) async throws -> PrivateEndpointValidationResponse {
    try await transport.post(
      path: privateEndpointPath(id, action: "validate"), requestBody: request,
      responseType: PrivateEndpointValidationResponse.self, options: options)
  }

  public func updatePrivateEndpointPricing(
    id: String, _ pricing: PrivateEndpointPricing, options: RequestOptions? = nil
  ) async throws -> PrivateEndpointResponse {
    try await updatePrivateEndpoint(id: id, .init(pricing: pricing), options: options)
  }

  private func privateEndpointPath(_ id: String, action: String? = nil) -> HTTPPath {
    let path = "private-endpoints/\(escapePathSegment(id))"
    return .preEscaped(action.map { "\(path)/\($0)" } ?? path)
  }

  /// Manages private endpoints using an organization management key.
  public var privateEndpoints: PrivateEndpointsResource { PrivateEndpointsResource(client: self) }

  public struct PrivateEndpointsResource: Sendable {
    let client: OpenRouterClient

    public func list(
      options: RequestOptions? = nil
    ) async throws -> ListPrivateEndpointsResponse {
      try await client.listPrivateEndpoints(options: options)
    }

    public func get(
      id: String, options: RequestOptions? = nil
    ) async throws -> PrivateEndpointResponse {
      try await client.getPrivateEndpoint(id: id, options: options)
    }

    public func create(
      _ request: CreatePrivateEndpointRequest, options: RequestOptions? = nil
    ) async throws -> ManagedPrivateEndpointResponse {
      try await client.createPrivateEndpoint(request, options: options)
    }

    public func update(
      id: String, _ request: UpdatePrivateEndpointRequest, options: RequestOptions? = nil
    ) async throws -> PrivateEndpointResponse {
      try await client.updatePrivateEndpoint(id: id, request, options: options)
    }

    public func delete(
      id: String, draftOnly: Bool? = nil, options: RequestOptions? = nil
    ) async throws -> DeletePrivateEndpointResponse {
      try await client.deletePrivateEndpoint(id: id, draftOnly: draftOnly, options: options)
    }

    public func activate(
      id: String, options: RequestOptions? = nil
    ) async throws -> ManagedPrivateEndpointResponse {
      try await client.activatePrivateEndpoint(id: id, options: options)
    }

    public func disable(
      id: String, options: RequestOptions? = nil
    ) async throws -> ManagedPrivateEndpointResponse {
      try await client.disablePrivateEndpoint(id: id, options: options)
    }

    public func enable(
      id: String, options: RequestOptions? = nil
    ) async throws -> ManagedPrivateEndpointResponse {
      try await client.enablePrivateEndpoint(id: id, options: options)
    }

    public func validate(
      id: String, _ request: ValidatePrivateEndpointRequest, options: RequestOptions? = nil
    ) async throws -> PrivateEndpointValidationResponse {
      try await client.validatePrivateEndpoint(id: id, request, options: options)
    }

    public func updatePricing(
      id: String, _ pricing: PrivateEndpointPricing, options: RequestOptions? = nil
    ) async throws -> PrivateEndpointResponse {
      try await client.updatePrivateEndpointPricing(id: id, pricing, options: options)
    }
  }
}
