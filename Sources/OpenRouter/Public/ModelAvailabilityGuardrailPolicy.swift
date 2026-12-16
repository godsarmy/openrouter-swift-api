public struct CreateModelAvailabilityGuardrailPolicyRequest: Encodable, Sendable, Equatable {
  public let apiKeyHashes: [String]?
  public let config: [String: JSONValue]
  public let isWorkspaceDefault: Bool?
  public let memberIDs: [String]?
  public let moveExistingAssignments: Bool?
  public let name: String
  public let optedOutAPIKeyHashes: [String]?
  public let optedOutMemberIDs: [String]?
  public let workspaceID: String?
  public let policyType = "model_availability"

  public init(
    config: [String: JSONValue], name: String, apiKeyHashes: [String]? = nil,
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

public struct UpdateModelAvailabilityGuardrailPolicyRequest: Encodable, Sendable, Equatable {
  public let apiKeyHashes: [String]?
  public let config: [String: JSONValue]
  public let isWorkspaceDefault: Bool?
  public let memberIDs: [String]?
  public let name: String
  public let optedOutAPIKeyHashes: [String]?
  public let optedOutMemberIDs: [String]?
  public let workspaceID: String?

  public init(
    config: [String: JSONValue], name: String, apiKeyHashes: [String]? = nil,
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

public struct ModelAvailabilityGuardrailPolicy: Decodable, Sendable, Equatable {
  public let config: [String: JSONValue]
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

public struct ModelAvailabilityGuardrailPolicySummary: Decodable, Sendable, Equatable {
  public let apiKeyCount: Int
  public let config: [String: JSONValue]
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

public struct ModelAvailabilityGuardrailPolicyDetail: Decodable, Sendable, Equatable {
  public let apiKeyHashes: [String]
  public let config: [String: JSONValue]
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

public struct ModelAvailabilityGuardrailPolicyResponse: Decodable, Sendable, Equatable {
  public let data: ModelAvailabilityGuardrailPolicy
}

public struct ModelAvailabilityGuardrailPolicyDetailResponse: Decodable, Sendable, Equatable {
  public let data: ModelAvailabilityGuardrailPolicyDetail
}

public struct ListModelAvailabilityGuardrailPoliciesResponse: Decodable, Sendable, Equatable {
  public let data: [ModelAvailabilityGuardrailPolicySummary]
  public let totalCount: Int

  private enum CodingKeys: String, CodingKey {
    case data
    case totalCount = "total_count"
  }
}
