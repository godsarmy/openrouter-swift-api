public struct GuardrailBudgetPolicyAuthoringConfig: Encodable, Sendable, Equatable {
  public let includeBYOKInBudgets: Bool
  public let limitUSD: Double?
  public let resetInterval: String?

  public init(includeBYOKInBudgets: Bool, limitUSD: Double?, resetInterval: String?) {
    self.includeBYOKInBudgets = includeBYOKInBudgets
    self.limitUSD = limitUSD
    self.resetInterval = resetInterval
  }

  private enum CodingKeys: String, CodingKey {
    case includeBYOKInBudgets = "include_byok_in_budgets"
    case limitUSD = "limit_usd"
    case resetInterval = "reset_interval"
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(includeBYOKInBudgets, forKey: .includeBYOKInBudgets)
    try container.encode(limitUSD, forKey: .limitUSD)
    try container.encode(resetInterval, forKey: .resetInterval)
  }
}

public struct GuardrailBudgetPolicyConfig: Decodable, Sendable, Equatable {
  public let includeBYOKInBudgets: Bool?
  public let limitUSD: Double?
  public let resetInterval: String?

  private enum CodingKeys: String, CodingKey {
    case includeBYOKInBudgets = "include_byok_in_budgets"
    case limitUSD = "limit_usd"
    case resetInterval = "reset_interval"
  }
}

public struct CreateBudgetGuardrailPolicyRequest: Encodable, Sendable, Equatable {
  public let apiKeyHashes: [String]?
  public let config: GuardrailBudgetPolicyAuthoringConfig
  public let isWorkspaceDefault: Bool?
  public let memberIDs: [String]?
  public let moveExistingAssignments: Bool?
  public let name: String
  public let optedOutAPIKeyHashes: [String]?
  public let optedOutMemberIDs: [String]?
  public let workspaceID: String?
  public let policyType = "budget"

  public init(
    config: GuardrailBudgetPolicyAuthoringConfig, name: String, apiKeyHashes: [String]? = nil,
    isWorkspaceDefault: Bool? = nil, memberIDs: [String]? = nil,
    moveExistingAssignments: Bool? = nil, optedOutAPIKeyHashes: [String]? = nil,
    optedOutMemberIDs: [String]? = nil, workspaceID: String? = nil
  ) {
    self.config = config
    self.name = name
    self.apiKeyHashes = apiKeyHashes
    self.isWorkspaceDefault = isWorkspaceDefault
    self.memberIDs = memberIDs
    self.moveExistingAssignments = moveExistingAssignments
    self.optedOutAPIKeyHashes = optedOutAPIKeyHashes
    self.optedOutMemberIDs = optedOutMemberIDs
    self.workspaceID = workspaceID
  }

  private enum CodingKeys: String, CodingKey {
    case apiKeyHashes = "api_key_hashes"
    case config
    case isWorkspaceDefault = "is_workspace_default"
    case memberIDs = "member_ids"
    case moveExistingAssignments = "move_existing_assignments"
    case name
    case optedOutAPIKeyHashes = "opted_out_api_key_hashes"
    case optedOutMemberIDs = "opted_out_member_ids"
    case workspaceID = "workspace_id"
    case policyType = "policy_type"
  }
}

public struct UpdateBudgetGuardrailPolicyRequest: Encodable, Sendable, Equatable {
  public let apiKeyHashes: [String]?
  public let config: GuardrailBudgetPolicyAuthoringConfig
  public let isWorkspaceDefault: Bool?
  public let memberIDs: [String]?
  public let name: String
  public let optedOutAPIKeyHashes: [String]?
  public let optedOutMemberIDs: [String]?
  public let workspaceID: String?

  public init(
    config: GuardrailBudgetPolicyAuthoringConfig, name: String, apiKeyHashes: [String]? = nil,
    isWorkspaceDefault: Bool? = nil, memberIDs: [String]? = nil,
    optedOutAPIKeyHashes: [String]? = nil, optedOutMemberIDs: [String]? = nil,
    workspaceID: String? = nil
  ) {
    self.config = config
    self.name = name
    self.apiKeyHashes = apiKeyHashes
    self.isWorkspaceDefault = isWorkspaceDefault
    self.memberIDs = memberIDs
    self.optedOutAPIKeyHashes = optedOutAPIKeyHashes
    self.optedOutMemberIDs = optedOutMemberIDs
    self.workspaceID = workspaceID
  }

  private enum CodingKeys: String, CodingKey {
    case apiKeyHashes = "api_key_hashes"
    case config
    case isWorkspaceDefault = "is_workspace_default"
    case memberIDs = "member_ids"
    case name
    case optedOutAPIKeyHashes = "opted_out_api_key_hashes"
    case optedOutMemberIDs = "opted_out_member_ids"
    case workspaceID = "workspace_id"
  }
}

public struct BudgetGuardrailPolicy: Decodable, Sendable, Equatable {
  public let config: GuardrailBudgetPolicyConfig
  public let id: String
  public let name: String
  public let policyType: String

  private enum CodingKeys: String, CodingKey {
    case config
    case id
    case name
    case policyType = "policy_type"
  }
}

public struct BudgetGuardrailPolicySummary: Decodable, Sendable, Equatable {
  public let apiKeyCount: Int
  public let config: GuardrailBudgetPolicyConfig
  public let id: String
  public let isLegacyMapped: Bool?
  public let isWorkspaceDefault: Bool?
  public let legacyGuardrailIDs: [String]?
  public let memberCount: Int
  public let name: String
  public let policyType: String
  public let replacedLegacyGuardrailIDs: [String]?
  public let updatedAt: String?

  private enum CodingKeys: String, CodingKey {
    case apiKeyCount = "api_key_count"
    case config
    case id
    case isLegacyMapped = "is_legacy_mapped"
    case isWorkspaceDefault = "is_workspace_default"
    case legacyGuardrailIDs = "legacy_guardrail_ids"
    case memberCount = "member_count"
    case name
    case policyType = "policy_type"
    case replacedLegacyGuardrailIDs = "replaced_legacy_guardrail_ids"
    case updatedAt = "updated_at"
  }
}

public struct BudgetGuardrailPolicyDetail: Decodable, Sendable, Equatable {
  public let apiKeyHashes: [String]
  public let config: GuardrailBudgetPolicyConfig
  public let id: String
  public let isWorkspaceDefault: Bool?
  public let memberIDs: [String]
  public let name: String
  public let optedOutAPIKeyHashes: [String]
  public let optedOutMemberIDs: [String]?
  public let overriddenAPIKeyHashes: [String]
  public let overriddenMemberIDs: [String]?
  public let policyType: String
  public let reference: String?
  public let replacesLegacyDefault: Bool?
  public let updatedAt: String?

  private enum CodingKeys: String, CodingKey {
    case apiKeyHashes = "api_key_hashes"
    case config
    case id
    case isWorkspaceDefault = "is_workspace_default"
    case memberIDs = "member_ids"
    case name
    case optedOutAPIKeyHashes = "opted_out_api_key_hashes"
    case optedOutMemberIDs = "opted_out_member_ids"
    case overriddenAPIKeyHashes = "overridden_api_key_hashes"
    case overriddenMemberIDs = "overridden_member_ids"
    case policyType = "policy_type"
    case reference
    case replacesLegacyDefault = "replaces_legacy_default"
    case updatedAt = "updated_at"
  }
}

public struct BudgetGuardrailPolicyResponse: Decodable, Sendable, Equatable {
  public let data: BudgetGuardrailPolicy
}

public struct BudgetGuardrailPolicyDetailResponse: Decodable, Sendable, Equatable {
  public let data: BudgetGuardrailPolicyDetail
}

public struct ListBudgetGuardrailPoliciesResponse: Decodable, Sendable, Equatable {
  public let data: [BudgetGuardrailPolicySummary]
  public let totalCount: Int

  private enum CodingKeys: String, CodingKey {
    case data
    case totalCount = "total_count"
  }
}
