import Foundation

extension OpenRouterClient {
  public func listBudgetPolicies(
    offset: Int? = nil, limit: Int? = nil, workspaceID: String? = nil,
    options: RequestOptions? = nil
  ) async throws -> ListBudgetGuardrailPoliciesResponse {
    var queryItems = budgetPolicyWorkspaceQuery(workspaceID)
    if let offset { queryItems.append(.init(name: "offset", value: String(offset))) }
    if let limit { queryItems.append(.init(name: "limit", value: String(limit))) }
    return try await transport.get(
      path: "guardrails/policies/budget", queryItems: queryItems,
      responseType: ListBudgetGuardrailPoliciesResponse.self, options: options)
  }

  public func createBudgetPolicy(
    _ request: CreateBudgetGuardrailPolicyRequest, options: RequestOptions? = nil
  ) async throws -> BudgetGuardrailPolicyResponse {
    try await transport.post(
      path: "guardrails/policies/budget", requestBody: request,
      responseType: BudgetGuardrailPolicyResponse.self, options: options)
  }

  public func getBudgetPolicy(
    id: String, workspaceID: String? = nil, options: RequestOptions? = nil
  ) async throws -> BudgetGuardrailPolicyDetailResponse {
    try await transport.get(
      path: .preEscaped("guardrails/policies/budget/\(escapePathSegment(id))"),
      queryItems: budgetPolicyWorkspaceQuery(workspaceID),
      responseType: BudgetGuardrailPolicyDetailResponse.self, options: options)
  }

  public func updateBudgetPolicy(
    id: String, _ request: UpdateBudgetGuardrailPolicyRequest, options: RequestOptions? = nil
  ) async throws -> BudgetGuardrailPolicyResponse {
    try await transport.put(
      path: .preEscaped("guardrails/policies/budget/\(escapePathSegment(id))"),
      requestBody: request,
      responseType: BudgetGuardrailPolicyResponse.self, options: options)
  }

  public func deleteBudgetPolicy(
    id: String, workspaceID: String? = nil, options: RequestOptions? = nil
  ) async throws -> DeleteGuardrailPolicyResponse {
    try await transport.delete(
      path: .preEscaped("guardrails/policies/budget/\(escapePathSegment(id))"),
      queryItems: budgetPolicyWorkspaceQuery(workspaceID),
      responseType: DeleteGuardrailPolicyResponse.self, options: options)
  }

  private func budgetPolicyWorkspaceQuery(_ workspaceID: String?) -> [URLQueryItem] {
    guard let workspaceID else { return [] }
    return [.init(name: "workspace_id", value: workspaceID)]
  }
}

extension OpenRouterClient.GuardrailsResource {
  public func listBudgetPolicies(
    offset: Int? = nil, limit: Int? = nil, workspaceID: String? = nil,
    options: RequestOptions? = nil
  ) async throws -> ListBudgetGuardrailPoliciesResponse {
    try await client.listBudgetPolicies(
      offset: offset, limit: limit, workspaceID: workspaceID, options: options)
  }

  public func createBudgetPolicy(
    _ request: CreateBudgetGuardrailPolicyRequest, options: RequestOptions? = nil
  ) async throws -> BudgetGuardrailPolicyResponse {
    try await client.createBudgetPolicy(request, options: options)
  }

  public func getBudgetPolicy(
    id: String, workspaceID: String? = nil, options: RequestOptions? = nil
  ) async throws -> BudgetGuardrailPolicyDetailResponse {
    try await client.getBudgetPolicy(id: id, workspaceID: workspaceID, options: options)
  }

  public func updateBudgetPolicy(
    id: String, _ request: UpdateBudgetGuardrailPolicyRequest, options: RequestOptions? = nil
  ) async throws -> BudgetGuardrailPolicyResponse {
    try await client.updateBudgetPolicy(id: id, request, options: options)
  }

  public func deleteBudgetPolicy(
    id: String, workspaceID: String? = nil, options: RequestOptions? = nil
  ) async throws -> DeleteGuardrailPolicyResponse {
    try await client.deleteBudgetPolicy(id: id, workspaceID: workspaceID, options: options)
  }
}
