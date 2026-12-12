public enum AccountGuardrailPolicyType: String, Encodable, Sendable {
  case budget, moderation
  case modelAvailability = "model_availability"
}

public struct GuardrailFloorReassignment: Encodable, Sendable, Equatable {
  public let policyID: String
  public let workspaceIDs: [String]

  public init(policyID: String, workspaceIDs: [String]) {
    self.policyID = policyID
    self.workspaceIDs = workspaceIDs
  }

  private enum CodingKeys: String, CodingKey {
    case policyID = "policy_id"
    case workspaceIDs = "workspace_ids"
  }
}

/// Policy configuration is sent as JSON, preserving explicit nulls and policy-specific fields.
public struct AccountGuardrailPolicyRequest: Encodable, Sendable, Equatable {
  public let name: String
  public let policyType: AccountGuardrailPolicyType
  public let config: [String: JSONValue]
  public let workspaceIDs: [String]?
  public let isDefault: Bool?
  public let optedOutWorkspaceIDs: [String]?
  public let keepPreviousDefaultWorkspaces: Bool?
  public let releasedFloorWorkspaceIDs: [String]?
  public let floorReassignment: GuardrailFloorReassignment?

  public init(
    name: String, policyType: AccountGuardrailPolicyType, config: [String: JSONValue],
    workspaceIDs: [String]? = nil, isDefault: Bool? = nil, optedOutWorkspaceIDs: [String]? = nil,
    keepPreviousDefaultWorkspaces: Bool? = nil, releasedFloorWorkspaceIDs: [String]? = nil,
    floorReassignment: GuardrailFloorReassignment? = nil
  ) {
    self.name = name
    self.policyType = policyType
    self.config = config
    self.workspaceIDs = workspaceIDs
    self.isDefault = isDefault
    self.optedOutWorkspaceIDs = optedOutWorkspaceIDs
    self.keepPreviousDefaultWorkspaces = keepPreviousDefaultWorkspaces
    self.releasedFloorWorkspaceIDs = releasedFloorWorkspaceIDs
    self.floorReassignment = floorReassignment
  }

  private enum CodingKeys: String, CodingKey {
    case name
    case policyType = "policy_type"
    case config
    case workspaceIDs = "workspace_ids"
    case isDefault = "is_default"
    case optedOutWorkspaceIDs = "opted_out_workspace_ids"
    case keepPreviousDefaultWorkspaces = "keep_previous_default_workspaces"
    case releasedFloorWorkspaceIDs = "released_floor_workspace_ids"
    case floorReassignment = "floor_reassignment"
  }
}

public struct AccountGuardrailPolicy: Decodable, Sendable, Equatable {
  public let id: String
  public let name: String
  public let policyType: String
  public let config: [String: JSONValue]
  public let createdAt: String
  public let updatedAt: String?
  public let isDefault: Bool
  public let workspaceCount: Int
  public let workspaceIDs: [String]
  public let optedOutWorkspaceIDs: [String]
  public let isSynced: Bool
  public let isWorkspaceDefaultSynced: Bool

  private enum CodingKeys: String, CodingKey {
    case id
    case name
    case policyType = "policy_type"
    case config
    case createdAt = "created_at"
    case updatedAt = "updated_at"
    case isDefault = "is_default"
    case workspaceCount = "workspace_count"
    case workspaceIDs = "workspace_ids"
    case optedOutWorkspaceIDs = "opted_out_workspace_ids"
    case isSynced = "is_synced"
    case isWorkspaceDefaultSynced = "is_workspace_default_synced"
  }
}

public struct ListAccountGuardrailPoliciesResponse: Decodable, Sendable, Equatable {
  public let data: [AccountGuardrailPolicy]
  public let totalCount: Int

  private enum CodingKeys: String, CodingKey {
    case data
    case totalCount = "total_count"
  }
}

public struct AccountGuardrailPolicyResponse: Decodable, Sendable, Equatable {
  public let data: AccountGuardrailPolicy
}

public struct DeleteGuardrailPolicyResponse: Decodable, Sendable, Equatable {
  public let data: Bool
}
