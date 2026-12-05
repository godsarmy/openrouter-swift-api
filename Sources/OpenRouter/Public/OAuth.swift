/// The public keys OpenRouter uses to sign access tokens.
public struct OAuthJWKS: Decodable, Sendable, Equatable {
  public let keys: [OAuthSigningKey]
}

public struct OAuthSigningKey: Decodable, Sendable, Equatable {
  public let kty: String
  public let crv: String
  public let kid: String
  public let x: String
  public let y: String
  public let alg: String
  public let use: String
}

public enum OAuthTokenScope: String, Sendable {
  case inference, management
}

/// Exchanges an identity-provider JWT under an organization federation policy.
public struct OAuthTokenExchangeRequest: Sendable, CustomStringConvertible,
  CustomDebugStringConvertible, CustomReflectable
{
  let subjectToken: String
  public let federationPolicyID: String
  public let scope: OAuthTokenScope?
  public let requestAccessTokenType: Bool

  public init(
    subjectToken: String, federationPolicyID: String, scope: OAuthTokenScope? = nil,
    requestAccessTokenType: Bool = false
  ) {
    self.subjectToken = subjectToken
    self.federationPolicyID = federationPolicyID
    self.scope = scope
    self.requestAccessTokenType = requestAccessTokenType
  }

  public var description: String { "OAuthTokenExchangeRequest(subjectToken: [REDACTED])" }
  public var debugDescription: String { description }
  public var customMirror: Mirror { Mirror(self, children: ["subjectToken": "[REDACTED]"]) }
}

public struct OAuthTokenExchangeResponse: Decodable, Sendable, CustomStringConvertible,
  CustomDebugStringConvertible, CustomReflectable
{
  public let accessToken: String
  public let issuedTokenType: String
  public let tokenType: String
  public let expiresIn: Int
  public let scope: String

  private enum CodingKeys: String, CodingKey {
    case accessToken = "access_token"
    case issuedTokenType = "issued_token_type"
    case tokenType = "token_type"
    case expiresIn = "expires_in"
    case scope
  }

  public var description: String { "OAuthTokenExchangeResponse(accessToken: [REDACTED])" }
  public var debugDescription: String { description }
  public var customMirror: Mirror { Mirror(self, children: ["accessToken": "[REDACTED]"]) }
}
