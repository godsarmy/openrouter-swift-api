import Foundation

extension OpenRouterClient {
  public func listModelAvailabilityPolicies(
    offset: Int? = nil, limit: Int? = nil, workspaceID: String? = nil,
    options: RequestOptions? = nil
  ) async throws -> ListModelAvailabilityGuardrailPoliciesResponse {
    var queryItems = modelAvailabilityPolicyWorkspaceQuery(workspaceID)
    if let offset { queryItems.append(.init(name: "offset", value: String(offset))) }
    if let limit { queryItems.append(.init(name: "limit", value: String(limit))) }
    return try await transport.get(
      path: "guardrails/policies/model-availability", queryItems: queryItems,
      responseType: ListModelAvailabilityGuardrailPoliciesResponse.self, options: options)
  }

  public func createModelAvailabilityPolicy(
    _ request: CreateModelAvailabilityGuardrailPolicyRequest, options: RequestOptions? = nil
  ) async throws -> ModelAvailabilityGuardrailPolicyResponse {
    try await transport.post(
      path: "guardrails/policies/model-availability", requestBody: request,
      responseType: ModelAvailabilityGuardrailPolicyResponse.self, options: options)
  }

  public func getModelAvailabilityPolicy(
    id: String, workspaceID: String? = nil, options: RequestOptions? = nil
  ) async throws -> ModelAvailabilityGuardrailPolicyDetailResponse {
    try await transport.get(
      path: .preEscaped("guardrails/policies/model-availability/\(escapePathSegment(id))"),
      queryItems: modelAvailabilityPolicyWorkspaceQuery(workspaceID),
      responseType: ModelAvailabilityGuardrailPolicyDetailResponse.self, options: options)
  }

  public func updateModelAvailabilityPolicy(
    id: String, _ request: UpdateModelAvailabilityGuardrailPolicyRequest,
    options: RequestOptions? = nil
  ) async throws -> ModelAvailabilityGuardrailPolicyResponse {
    try await transport.put(
      path: .preEscaped("guardrails/policies/model-availability/\(escapePathSegment(id))"),
      requestBody: request,
      responseType: ModelAvailabilityGuardrailPolicyResponse.self, options: options)
  }

  public func deleteModelAvailabilityPolicy(
    id: String, workspaceID: String? = nil, options: RequestOptions? = nil
  ) async throws -> DeleteGuardrailPolicyResponse {
    try await transport.delete(
      path: .preEscaped("guardrails/policies/model-availability/\(escapePathSegment(id))"),
      queryItems: modelAvailabilityPolicyWorkspaceQuery(workspaceID),
      responseType: DeleteGuardrailPolicyResponse.self, options: options)
  }

  private func modelAvailabilityPolicyWorkspaceQuery(_ workspaceID: String?) -> [URLQueryItem] {
    guard let workspaceID else { return [] }
    return [.init(name: "workspace_id", value: workspaceID)]
  }
}

extension OpenRouterClient.GuardrailsResource {
  public func listModelAvailabilityPolicies(
    offset: Int? = nil, limit: Int? = nil, workspaceID: String? = nil,
    options: RequestOptions? = nil
  ) async throws -> ListModelAvailabilityGuardrailPoliciesResponse {
    try await client.listModelAvailabilityPolicies(
      offset: offset, limit: limit, workspaceID: workspaceID, options: options)
  }

  public func createModelAvailabilityPolicy(
    _ request: CreateModelAvailabilityGuardrailPolicyRequest, options: RequestOptions? = nil
  ) async throws -> ModelAvailabilityGuardrailPolicyResponse {
    try await client.createModelAvailabilityPolicy(request, options: options)
  }

  public func getModelAvailabilityPolicy(
    id: String, workspaceID: String? = nil, options: RequestOptions? = nil
  ) async throws -> ModelAvailabilityGuardrailPolicyDetailResponse {
    try await client.getModelAvailabilityPolicy(id: id, workspaceID: workspaceID, options: options)
  }

  public func updateModelAvailabilityPolicy(
    id: String, _ request: UpdateModelAvailabilityGuardrailPolicyRequest,
    options: RequestOptions? = nil
  ) async throws -> ModelAvailabilityGuardrailPolicyResponse {
    try await client.updateModelAvailabilityPolicy(id: id, request, options: options)
  }

  public func deleteModelAvailabilityPolicy(
    id: String, workspaceID: String? = nil, options: RequestOptions? = nil
  ) async throws -> DeleteGuardrailPolicyResponse {
    try await client.deleteModelAvailabilityPolicy(
      id: id, workspaceID: workspaceID, options: options)
  }
}
