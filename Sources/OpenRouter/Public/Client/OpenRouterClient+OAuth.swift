import Foundation

extension OpenRouterClient {
  /// Fetches public signing keys. The session must have no default Authorization header.
  public func getOAuthJWKS(options: RequestOptions? = nil) async throws -> OAuthJWKS {
    try await transport.get(
      path: "oauth/jwks", responseType: OAuthJWKS.self, requiresAPIKey: false, options: options)
  }

  /// Exchanges an identity-provider JWT without sending the client's bearer API key.
  public func exchangeOAuthToken(
    _ request: OAuthTokenExchangeRequest, options: RequestOptions? = nil
  ) async throws -> OAuthTokenExchangeResponse {
    var fields = [
      ("grant_type", "urn:ietf:params:oauth:grant-type:token-exchange"),
      ("subject_token_type", "urn:ietf:params:oauth:token-type:jwt"),
      ("subject_token", request.subjectToken),
      ("federation_policy_id", request.federationPolicyID),
    ]
    if let scope = request.scope { fields.append(("scope", scope.rawValue)) }
    if request.requestAccessTokenType {
      fields.append(("requested_token_type", "urn:ietf:params:oauth:token-type:access_token"))
    }
    do {
      return try await transport.postPublicForm(
        path: "oauth/token", fields: fields,
        responseType: OAuthTokenExchangeResponse.self, options: options)
    } catch OpenRouterError.apiError(let statusCode, let code, _, let rawBody) {
      // Keep the OAuth error identifier while discarding details that may echo credentials.
      let oauthError = rawBody.flatMap { body in
        try? JSONDecoder().decode(OAuthErrorBody.self, from: Data(body.utf8))
      }
      throw OpenRouterError.apiError(
        statusCode: statusCode, code: code, message: oauthError?.error.rawValue, rawBody: nil)
    } catch OpenRouterError.decodingFailed(let statusCode, _) {
      throw OpenRouterError.decodingFailed(
        statusCode: statusCode, underlying: "Invalid OAuth token response")
    }
  }

  public var oauth: OAuthResource { OAuthResource(client: self) }

  public struct OAuthResource: Sendable {
    fileprivate let client: OpenRouterClient

    public func jwks(options: RequestOptions? = nil) async throws -> OAuthJWKS {
      try await client.getOAuthJWKS(options: options)
    }

    public func exchangeToken(
      _ request: OAuthTokenExchangeRequest, options: RequestOptions? = nil
    ) async throws -> OAuthTokenExchangeResponse {
      try await client.exchangeOAuthToken(request, options: options)
    }
  }
}

private struct OAuthErrorBody: Decodable {
  enum Code: String, Decodable {
    case invalidRequest = "invalid_request"
    case invalidGrant = "invalid_grant"
    case unsupportedGrantType = "unsupported_grant_type"
    case invalidScope = "invalid_scope"
    case serverError = "server_error"
    case temporarilyUnavailable = "temporarily_unavailable"
  }

  let error: Code
}
