import Foundation

extension OpenRouterClient {
  public func listModerationPolicies(
    offset: Int? = nil, limit: Int? = nil, workspaceID: String? = nil,
    options: RequestOptions? = nil
  ) async throws -> ListModerationGuardrailPoliciesResponse {
    var queryItems = moderationPolicyWorkspaceQuery(workspaceID)
    if let offset { queryItems.append(.init(name: "offset", value: String(offset))) }
    if let limit { queryItems.append(.init(name: "limit", value: String(limit))) }
    return try await transport.get(
      path: "guardrails/policies/moderation", queryItems: queryItems,
      responseType: ListModerationGuardrailPoliciesResponse.self, options: options)
  }

  public func createModerationPolicy(
    _ request: CreateModerationGuardrailPolicyRequest, options: RequestOptions? = nil
  ) async throws -> ModerationGuardrailPolicyResponse {
    try await transport.post(
      path: "guardrails/policies/moderation", requestBody: request,
      responseType: ModerationGuardrailPolicyResponse.self, options: options)
  }

  public func getModerationPolicy(
    id: String, workspaceID: String? = nil, options: RequestOptions? = nil
  ) async throws -> ModerationGuardrailPolicyDetailResponse {
    try await transport.get(
      path: .preEscaped("guardrails/policies/moderation/\(escapePathSegment(id))"),
      queryItems: moderationPolicyWorkspaceQuery(workspaceID),
      responseType: ModerationGuardrailPolicyDetailResponse.self, options: options)
  }

  public func updateModerationPolicy(
    id: String, _ request: UpdateModerationGuardrailPolicyRequest, options: RequestOptions? = nil
  ) async throws -> ModerationGuardrailPolicyResponse {
    try await transport.put(
      path: .preEscaped("guardrails/policies/moderation/\(escapePathSegment(id))"),
      requestBody: request,
      responseType: ModerationGuardrailPolicyResponse.self, options: options)
  }

  public func deleteModerationPolicy(
    id: String, workspaceID: String? = nil, options: RequestOptions? = nil
  ) async throws -> DeleteGuardrailPolicyResponse {
    try await transport.delete(
      path: .preEscaped("guardrails/policies/moderation/\(escapePathSegment(id))"),
      queryItems: moderationPolicyWorkspaceQuery(workspaceID),
      responseType: DeleteGuardrailPolicyResponse.self, options: options)
  }

  private func moderationPolicyWorkspaceQuery(_ workspaceID: String?) -> [URLQueryItem] {
    guard let workspaceID else { return [] }
    return [.init(name: "workspace_id", value: workspaceID)]
  }
}

extension OpenRouterClient.GuardrailsResource {
  public func listModerationPolicies(
    offset: Int? = nil, limit: Int? = nil, workspaceID: String? = nil,
    options: RequestOptions? = nil
  ) async throws -> ListModerationGuardrailPoliciesResponse {
    try await client.listModerationPolicies(
      offset: offset, limit: limit, workspaceID: workspaceID, options: options)
  }

  public func createModerationPolicy(
    _ request: CreateModerationGuardrailPolicyRequest, options: RequestOptions? = nil
  ) async throws -> ModerationGuardrailPolicyResponse {
    try await client.createModerationPolicy(request, options: options)
  }

  public func getModerationPolicy(
    id: String, workspaceID: String? = nil, options: RequestOptions? = nil
  ) async throws -> ModerationGuardrailPolicyDetailResponse {
    try await client.getModerationPolicy(id: id, workspaceID: workspaceID, options: options)
  }

  public func updateModerationPolicy(
    id: String, _ request: UpdateModerationGuardrailPolicyRequest, options: RequestOptions? = nil
  ) async throws -> ModerationGuardrailPolicyResponse {
    try await client.updateModerationPolicy(id: id, request, options: options)
  }

  public func deleteModerationPolicy(
    id: String, workspaceID: String? = nil, options: RequestOptions? = nil
  ) async throws -> DeleteGuardrailPolicyResponse {
    try await client.deleteModerationPolicy(id: id, workspaceID: workspaceID, options: options)
  }
}
