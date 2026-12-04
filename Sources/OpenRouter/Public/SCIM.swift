/// A workspace role granted by a SCIM group mapping.
public enum SCIMGroupRole: String, Codable, Sendable {
  case admin, member
}

public struct CreateSCIMGroupMappingRequest: Encodable, Sendable, Equatable {
  public var scimGroupID: String
  public var workspaceID: String
  public var role: SCIMGroupRole

  public init(scimGroupID: String, workspaceID: String, role: SCIMGroupRole) {
    self.scimGroupID = scimGroupID
    self.workspaceID = workspaceID
    self.role = role
  }

  private enum CodingKeys: String, CodingKey {
    case scimGroupID = "scim_group_id"
    case workspaceID = "workspace_id"
    case role
  }
}

public struct UpdateSCIMGroupMappingRequest: Encodable, Sendable, Equatable {
  public var role: SCIMGroupRole

  public init(role: SCIMGroupRole) {
    self.role = role
  }
}

public struct SCIMGroup: Decodable, Sendable, Equatable {
  public let id: String
  public let organizationID: String
  public let createdAt: String
  public let updatedAt: String
  public let displayName: String
  public let externalID: String?

  private enum CodingKeys: String, CodingKey {
    case id
    case organizationID = "organization_id"
    case createdAt = "created_at"
    case updatedAt = "updated_at"
    case displayName = "display_name"
    case externalID = "external_id"
  }
}

public struct SCIMGroupMapping: Decodable, Sendable, Equatable {
  public let id: String
  public let organizationID: String
  public let createdAt: String
  public let updatedAt: String
  public let scimGroupID: String
  public let workspaceID: String
  public let role: String

  private enum CodingKeys: String, CodingKey {
    case id
    case organizationID = "organization_id"
    case createdAt = "created_at"
    case updatedAt = "updated_at"
    case scimGroupID = "scim_group_id"
    case workspaceID = "workspace_id"
    case role
  }
}

public struct SCIMSyncJob: Decodable, Sendable, Equatable {
  public let id: String
  public let status: String
  public let syncedGroups: Int?
  public let deletedGroups: Int?
  public let errorMessage: String?
  public let createdAt: String
  public let startedAt: String?
  public let finishedAt: String?

  private enum CodingKeys: String, CodingKey {
    case id
    case status
    case syncedGroups = "synced_groups"
    case deletedGroups = "deleted_groups"
    case errorMessage = "error_message"
    case createdAt = "created_at"
    case startedAt = "started_at"
    case finishedAt = "finished_at"
  }
}

public struct ListSCIMGroupsResponse: Decodable, Sendable, Equatable {
  public let data: [SCIMGroup]
  public let totalCount: Int

  private enum CodingKeys: String, CodingKey {
    case data
    case totalCount = "total_count"
  }
}

public struct ListSCIMGroupMappingsResponse: Decodable, Sendable, Equatable {
  public let data: [SCIMGroupMapping]
  public let totalCount: Int

  private enum CodingKeys: String, CodingKey {
    case data
    case totalCount = "total_count"
  }
}

public struct SCIMGroupMappingResponse: Decodable, Sendable, Equatable {
  public let data: SCIMGroupMapping
}

public struct DeleteSCIMGroupMappingResponse: Decodable, Sendable, Equatable {
  public let deleted: Bool
}

public struct SCIMSyncJobResponse: Decodable, Sendable, Equatable {
  public let data: SCIMSyncJob
}
