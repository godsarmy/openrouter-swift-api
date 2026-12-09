public struct VaultInternConnectionsResponse: Decodable, Sendable, Equatable {
  public let data: [VaultConnection]
  /// Routing metadata may be null, including when the caller is not the intern.
  public let routing: VaultRoutingTable?
  public let routingText: String?

  private enum CodingKeys: String, CodingKey {
    case data
    case routing
    case routingText = "routing_text"
  }
}

public struct VaultRoutingTable: Decodable, Sendable, Equatable {
  public let agentID: String
  public let customOrigins: [VaultCustomOrigin]
  public let github: VaultGitHubRouting
  public let google: VaultGoogleRouting
  public let hostRules: [VaultHostRule]
  public let mcpOrigins: [VaultMCPOrigin]
  public let readAt: String
  public let secrets: [VaultRoutingSecret]
  public let slack: VaultSlackRouting

  private enum CodingKeys: String, CodingKey {
    case agentID = "agent_id"
    case customOrigins = "custom_origins"
    case github
    case google
    case hostRules = "host_rules"
    case mcpOrigins = "mcp_origins"
    case readAt = "read_at"
    case secrets
    case slack
  }
}

public struct VaultSlackRouting: Decodable, Sendable, Equatable {
  public let memberLinks: [VaultSlackMemberLink]

  private enum CodingKeys: String, CodingKey {
    case memberLinks = "member_links"
  }
}

public struct VaultSlackMemberLink: Decodable, Sendable, Equatable {
  public let holdsToken: Bool
  public let slackUserID: String

  private enum CodingKeys: String, CodingKey {
    case holdsToken = "holds_token"
    case slackUserID = "slack_user_id"
  }
}

public struct VaultRoutingSecret: Decodable, Sendable, Equatable {
  public let createdAt: String
  public let hosts: [String]?
  public let name: String
  public let scope: String

  private enum CodingKeys: String, CodingKey {
    case createdAt = "created_at"
    case hosts
    case name
    case scope
  }
}

public struct VaultMCPOrigin: Decodable, Sendable, Equatable {
  public let accountKey: String?
  public let host: String
  public let isPersonal: Bool
  public let routes: [VaultOriginRoute]
  public let status: VaultOriginStatus?

  private enum CodingKeys: String, CodingKey {
    case accountKey = "account_key"
    case host
    case isPersonal = "is_personal"
    case routes
    case status
  }
}

public struct VaultOriginRoute: Decodable, Sendable, Equatable {
  public let host: String
  public let pathPrefix: String?

  private enum CodingKeys: String, CodingKey {
    case host
    case pathPrefix = "path_prefix"
  }
}

public struct VaultHostRule: Decodable, Sendable, Equatable {
  public let holdsSecret: Bool
  public let host: String
  public let secretName: String

  private enum CodingKeys: String, CodingKey {
    case holdsSecret = "holds_secret"
    case host
    case secretName = "secret_name"
  }
}

public struct VaultGoogleRouting: Decodable, Sendable, Equatable {
  public let accounts: [VaultGoogleAccount]
}

public struct VaultGoogleAccount: Decodable, Sendable, Equatable {
  public let delegatedCapabilities: [String]
  public let email: String
  public let holdsGrant: Bool
  public let isDelegatedToIntern: Bool
  public let scope: String

  private enum CodingKeys: String, CodingKey {
    case delegatedCapabilities = "delegated_capabilities"
    case email
    case holdsGrant = "holds_grant"
    case isDelegatedToIntern = "is_delegated_to_intern"
    case scope
  }
}

public struct VaultGitHubRouting: Decodable, Sendable, Equatable {
  public let apps: [VaultGitHubApp]
  public let tokens: [VaultGitHubTokenMetadata]
}

public struct VaultGitHubTokenMetadata: Decodable, Sendable, Equatable {
  public let holdsToken: Bool
  public let login: String
  public let owner: String?
  public let repositoryCount: Int?
  public let scope: String

  private enum CodingKeys: String, CodingKey {
    case holdsToken = "holds_token"
    case login
    case owner
    case repositoryCount = "repository_count"
    case scope
  }
}

public struct VaultGitHubApp: Decodable, Sendable, Equatable {
  public let appID: String?
  public let appSlug: String?
  public let installations: [VaultGitHubInstallation]
  public let memberLinks: [VaultGitHubMemberLink]
  public let scope: String

  private enum CodingKeys: String, CodingKey {
    case appID = "app_id"
    case appSlug = "app_slug"
    case installations
    case memberLinks = "member_links"
    case scope
  }
}

public struct VaultGitHubMemberLink: Decodable, Sendable, Equatable {
  public let holdsToken: Bool
  public let login: String
  public let via: String

  private enum CodingKeys: String, CodingKey {
    case holdsToken = "holds_token"
    case login
    case via
  }
}

public struct VaultGitHubInstallation: Decodable, Sendable, Equatable {
  public let account: String
  public let accountType: String?
  public let coverage: VaultGitHubCoverage?
  public let credentialID: String
  public let holdsToken: Bool
  public let isEnabled: Bool
  public let isOffForIntern: Bool
  public let shadowedBy: String?

  private enum CodingKeys: String, CodingKey {
    case account
    case accountType = "account_type"
    case coverage
    case credentialID = "credential_id"
    case holdsToken = "holds_token"
    case isEnabled = "is_enabled"
    case isOffForIntern = "is_off_for_intern"
    case shadowedBy = "shadowed_by"
  }
}

public struct VaultGitHubCoverage: Decodable, Sendable, Equatable {
  public let checkedAt: String
  public let repositoryCount: Int?
  public let selection: String

  private enum CodingKeys: String, CodingKey {
    case checkedAt = "checked_at"
    case repositoryCount = "repository_count"
    case selection
  }
}

public struct VaultCustomOrigin: Decodable, Sendable, Equatable {
  public let host: String
  public let pathPrefix: String?
  public let status: VaultOriginStatus

  private enum CodingKeys: String, CodingKey {
    case host
    case pathPrefix = "path_prefix"
    case status
  }
}

public struct VaultOriginStatus: Decodable, Sendable, Equatable {
  public let failure: String?
  public let state: String
}

public struct VaultConnection: Decodable, Sendable, Equatable {
  public let key: String
}
