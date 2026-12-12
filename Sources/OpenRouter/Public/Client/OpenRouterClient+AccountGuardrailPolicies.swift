import Foundation

extension OpenRouterClient {
  public func listAccountPolicies(
    offset: Int? = nil, limit: Int? = nil, options: RequestOptions? = nil
  ) async throws -> ListAccountGuardrailPoliciesResponse {
    var queryItems: [URLQueryItem] = []
    if let offset { queryItems.append(.init(name: "offset", value: String(offset))) }
    if let limit { queryItems.append(.init(name: "limit", value: String(limit))) }
    return try await transport.get(
      path: "guardrails/policies/account", queryItems: queryItems,
      responseType: ListAccountGuardrailPoliciesResponse.self, options: options)
  }

  public func createAccountPolicy(
    _ request: AccountGuardrailPolicyRequest, options: RequestOptions? = nil
  ) async throws -> AccountGuardrailPolicyResponse {
    try await transport.post(
      path: "guardrails/policies/account", requestBody: request,
      responseType: AccountGuardrailPolicyResponse.self, options: options)
  }

  /// Replaces the policy and its workspace coverage.
  public func updateAccountPolicy(
    id: String, _ request: AccountGuardrailPolicyRequest, options: RequestOptions? = nil
  ) async throws -> AccountGuardrailPolicyResponse {
    try await transport.put(
      path: .preEscaped("guardrails/policies/account/\(escapePathSegment(id))"),
      requestBody: request, responseType: AccountGuardrailPolicyResponse.self, options: options)
  }

  public func deleteAccountPolicy(
    id: String, options: RequestOptions? = nil
  ) async throws -> DeleteGuardrailPolicyResponse {
    try await transport.delete(
      path: .preEscaped("guardrails/policies/account/\(escapePathSegment(id))"),
      responseType: DeleteGuardrailPolicyResponse.self, options: options)
  }
}

extension OpenRouterClient.GuardrailsResource {
  public func listAccountPolicies(
    offset: Int? = nil, limit: Int? = nil, options: RequestOptions? = nil
  ) async throws -> ListAccountGuardrailPoliciesResponse {
    try await client.listAccountPolicies(offset: offset, limit: limit, options: options)
  }

  public func createAccountPolicy(
    _ request: AccountGuardrailPolicyRequest, options: RequestOptions? = nil
  ) async throws -> AccountGuardrailPolicyResponse {
    try await client.createAccountPolicy(request, options: options)
  }

  public func updateAccountPolicy(
    id: String, _ request: AccountGuardrailPolicyRequest, options: RequestOptions? = nil
  ) async throws -> AccountGuardrailPolicyResponse {
    try await client.updateAccountPolicy(id: id, request, options: options)
  }

  public func deleteAccountPolicy(
    id: String, options: RequestOptions? = nil
  ) async throws -> DeleteGuardrailPolicyResponse {
    try await client.deleteAccountPolicy(id: id, options: options)
  }
}
