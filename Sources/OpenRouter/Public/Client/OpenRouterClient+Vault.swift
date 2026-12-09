import Foundation

extension OpenRouterClient {
  public func listVaultSecrets(
    limit: Int? = nil, offset: Int? = nil, options: RequestOptions? = nil
  ) async throws -> VaultSecretListResponse {
    try await transport.get(
      path: "vault/secrets", queryItems: vaultPage(limit: limit, offset: offset),
      responseType: VaultSecretListResponse.self, options: options)
  }

  public func storeVaultSecret(
    name: String, _ request: VaultSecretWriteRequest, options: RequestOptions? = nil
  ) async throws -> VaultSecretResponse {
    try await writeVaultSecret(
      path: "vault/secrets/\(escapePathSegment(name))", request: request, options: options)
  }

  public func deleteVaultSecret(
    name: String, options: RequestOptions? = nil
  ) async throws {
    try await transport.deleteNoContent(
      path: .preEscaped("vault/secrets/\(escapePathSegment(name))"), options: options)
  }

  public func listInternVaultSecrets(
    internID: String, limit: Int? = nil, offset: Int? = nil, options: RequestOptions? = nil
  ) async throws -> VaultSecretListResponse {
    try await transport.get(
      path: .preEscaped(internVaultPath(internID) + "/secrets"),
      queryItems: vaultPage(limit: limit, offset: offset),
      responseType: VaultSecretListResponse.self, options: options)
  }

  public func storeInternVaultSecret(
    internID: String, name: String, _ request: VaultSecretWriteRequest,
    options: RequestOptions? = nil
  ) async throws -> VaultSecretResponse {
    try await writeVaultSecret(
      path: internVaultPath(internID) + "/secrets/\(escapePathSegment(name))",
      request: request, options: options)
  }

  public func deleteInternVaultSecret(
    internID: String, name: String, options: RequestOptions? = nil
  ) async throws {
    try await transport.deleteNoContent(
      path: .preEscaped(internVaultPath(internID) + "/secrets/\(escapePathSegment(name))"),
      options: options)
  }

  public func listInternEffectiveVaultSecrets(
    internID: String, limit: Int? = nil, offset: Int? = nil, options: RequestOptions? = nil
  ) async throws -> VaultEffectiveSecretListResponse {
    try await transport.get(
      path: .preEscaped(internVaultPath(internID) + "/effective-secrets"),
      queryItems: vaultPage(limit: limit, offset: offset),
      responseType: VaultEffectiveSecretListResponse.self, options: options)
  }

  public func copyVaultSecretsToIntern(
    internID: String, _ request: VaultSecretCopyRequest, options: RequestOptions? = nil
  ) async throws -> VaultSecretCopyResponse {
    try await transport.post(
      path: .preEscaped(internVaultPath(internID) + "/secrets/copy"), requestBody: request,
      responseType: VaultSecretCopyResponse.self, options: options)
  }

  /// Lists enabled connections visible to the intern within the API key's workspace.
  public func listInternConnections(
    internID: String, options: RequestOptions? = nil
  ) async throws -> VaultInternConnectionsResponse {
    try await transport.get(
      path: .preEscaped(internVaultPath(internID) + "/connections"),
      responseType: VaultInternConnectionsResponse.self, options: options)
  }

  private func internVaultPath(_ internID: String) -> String {
    "vault/interns/\(escapePathSegment(internID))"
  }

  private func vaultPage(limit: Int?, offset: Int?) -> [URLQueryItem] {
    var items: [URLQueryItem] = []
    if let limit { items.append(.init(name: "limit", value: String(limit))) }
    if let offset { items.append(.init(name: "offset", value: String(offset))) }
    return items
  }

  private func writeVaultSecret(
    path: String, request: VaultSecretWriteRequest, options: RequestOptions?
  ) async throws -> VaultSecretResponse {
    do {
      return try await transport.put(
        path: .preEscaped(path), requestBody: request,
        responseType: VaultSecretResponse.self, options: options)
    } catch OpenRouterError.apiError(let statusCode, let code, _, _) {
      // A validation response can echo submitted fields.
      throw OpenRouterError.apiError(statusCode: statusCode, code: code, message: nil, rawBody: nil)
    } catch OpenRouterError.decodingFailed(let statusCode, _) {
      throw OpenRouterError.decodingFailed(
        statusCode: statusCode, underlying: "Invalid Vault metadata")
    }
  }

  /// Accesses Vault within the workspace selected by the API key.
  public var vault: VaultResource { VaultResource(client: self) }

  public struct VaultResource: Sendable {
    fileprivate let client: OpenRouterClient

    public func listSecrets(
      limit: Int? = nil, offset: Int? = nil, options: RequestOptions? = nil
    ) async throws -> VaultSecretListResponse {
      try await client.listVaultSecrets(limit: limit, offset: offset, options: options)
    }

    public func storeSecret(
      name: String, _ request: VaultSecretWriteRequest, options: RequestOptions? = nil
    ) async throws -> VaultSecretResponse {
      try await client.storeVaultSecret(name: name, request, options: options)
    }

    public func deleteSecret(
      name: String, options: RequestOptions? = nil
    ) async throws {
      try await client.deleteVaultSecret(name: name, options: options)
    }

    public func listInternSecrets(
      internID: String, limit: Int? = nil, offset: Int? = nil, options: RequestOptions? = nil
    ) async throws -> VaultSecretListResponse {
      try await client.listInternVaultSecrets(
        internID: internID, limit: limit, offset: offset, options: options)
    }

    public func storeInternSecret(
      internID: String, name: String, _ request: VaultSecretWriteRequest,
      options: RequestOptions? = nil
    ) async throws -> VaultSecretResponse {
      try await client.storeInternVaultSecret(
        internID: internID, name: name, request, options: options)
    }

    public func deleteInternSecret(
      internID: String, name: String, options: RequestOptions? = nil
    ) async throws {
      try await client.deleteInternVaultSecret(internID: internID, name: name, options: options)
    }

    public func listEffectiveSecrets(
      internID: String, limit: Int? = nil, offset: Int? = nil, options: RequestOptions? = nil
    ) async throws -> VaultEffectiveSecretListResponse {
      try await client.listInternEffectiveVaultSecrets(
        internID: internID, limit: limit, offset: offset, options: options)
    }

    public func listInternConnections(
      internID: String, options: RequestOptions? = nil
    ) async throws -> VaultInternConnectionsResponse {
      try await client.listInternConnections(internID: internID, options: options)
    }

    public func copySecretsToIntern(
      internID: String, _ request: VaultSecretCopyRequest, options: RequestOptions? = nil
    ) async throws -> VaultSecretCopyResponse {
      try await client.copyVaultSecretsToIntern(internID: internID, request, options: options)
    }
  }
}
