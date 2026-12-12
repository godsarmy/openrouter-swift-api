import Foundation

extension OpenRouterClient {
  public func listSCIMGroups(
    offset: Int? = nil, limit: Int? = nil, displayName: String? = nil, externalID: String? = nil,
    options: RequestOptions? = nil
  ) async throws -> ListSCIMGroupsResponse {
    let queryItems = scimQueryItems([
      ("offset", offset.map(String.init)), ("limit", limit.map(String.init)),
      ("display_name", displayName), ("external_id", externalID),
    ])
    return try await transport.get(
      path: "scim/groups", queryItems: queryItems, responseType: ListSCIMGroupsResponse.self,
      options: options)
  }

  public func listSCIMGroupMappings(
    offset: Int? = nil, limit: Int? = nil, options: RequestOptions? = nil
  ) async throws -> ListSCIMGroupMappingsResponse {
    try await transport.get(
      path: "scim/group-mappings",
      queryItems: scimQueryItems([
        ("offset", offset.map(String.init)), ("limit", limit.map(String.init)),
      ]),
      responseType: ListSCIMGroupMappingsResponse.self, options: options)
  }

  public func getSCIMGroupMapping(
    id: String, options: RequestOptions? = nil
  ) async throws -> SCIMGroupMappingResponse {
    try await transport.get(
      path: .preEscaped("scim/group-mappings/\(escapePathSegment(id))"),
      responseType: SCIMGroupMappingResponse.self, options: options)
  }

  public func createSCIMGroupMapping(
    _ request: CreateSCIMGroupMappingRequest, options: RequestOptions? = nil
  ) async throws -> SCIMGroupMappingResponse {
    try await transport.post(
      path: "scim/group-mappings", requestBody: request,
      responseType: SCIMGroupMappingResponse.self, options: options)
  }

  public func updateSCIMGroupMapping(
    id: String, _ request: UpdateSCIMGroupMappingRequest, options: RequestOptions? = nil
  ) async throws -> SCIMGroupMappingResponse {
    try await transport.patch(
      path: .preEscaped("scim/group-mappings/\(escapePathSegment(id))"), requestBody: request,
      responseType: SCIMGroupMappingResponse.self, options: options)
  }

  /// Deletes the mapping with an explicit choice about retaining workspace memberships.
  public func deleteSCIMGroupMapping(
    id: String, keepMembers: Bool, options: RequestOptions? = nil
  ) async throws -> DeleteSCIMGroupMappingResponse {
    try await transport.delete(
      path: .preEscaped("scim/group-mappings/\(escapePathSegment(id))"),
      queryItems: [.init(name: "keep_members", value: String(keepMembers))],
      responseType: DeleteSCIMGroupMappingResponse.self, options: options)
  }

  /// Queues a directory sync. Read the returned job ID to check progress separately.
  public func createSCIMSyncJob(
    options: RequestOptions? = nil
  ) async throws -> SCIMSyncJobResponse {
    try await transport.post(
      path: .raw("scim/sync-jobs"), responseType: SCIMSyncJobResponse.self, options: options)
  }

  public func getSCIMSyncJob(
    id: String, options: RequestOptions? = nil
  ) async throws -> SCIMSyncJobResponse {
    try await transport.get(
      path: .preEscaped("scim/sync-jobs/\(escapePathSegment(id))"),
      responseType: SCIMSyncJobResponse.self, options: options)
  }

  public func listSCIMOrganizationRoleMappings(
    options: RequestOptions? = nil
  ) async throws -> ListSCIMOrganizationRoleMappingsResponse {
    try await transport.get(
      path: "scim/organization-role-mappings",
      responseType: ListSCIMOrganizationRoleMappingsResponse.self, options: options)
  }

  /// Maps a group to an organization role applied at the next SCIM sync.
  public func createSCIMOrganizationRoleMapping(
    _ request: CreateSCIMOrganizationRoleMappingRequest, options: RequestOptions? = nil
  ) async throws -> CreateSCIMOrganizationRoleMappingResponse {
    try await transport.post(
      path: "scim/organization-role-mappings", requestBody: request,
      responseType: CreateSCIMOrganizationRoleMappingResponse.self, options: options)
  }

  /// Removes a mapping. The server rejects deletion of the last admin mapping.
  public func deleteSCIMOrganizationRoleMapping(
    id: String, options: RequestOptions? = nil
  ) async throws -> DeleteSCIMOrganizationRoleMappingResponse {
    try await transport.delete(
      path: .preEscaped("scim/organization-role-mappings/\(escapePathSegment(id))"),
      responseType: DeleteSCIMOrganizationRoleMappingResponse.self, options: options)
  }

  private func scimQueryItems(_ filters: [(String, String?)]) -> [URLQueryItem] {
    filters.compactMap { name, value in value.map { URLQueryItem(name: name, value: $0) } }
  }

  /// Manages an Enterprise SCIM directory using an organization management key.
  public var scim: SCIMResource { SCIMResource(client: self) }

  public struct SCIMResource: Sendable {
    let client: OpenRouterClient

    public func listOrganizationRoleMappings(
      options: RequestOptions? = nil
    ) async throws -> ListSCIMOrganizationRoleMappingsResponse {
      try await client.listSCIMOrganizationRoleMappings(options: options)
    }

    public func createOrganizationRoleMapping(
      _ request: CreateSCIMOrganizationRoleMappingRequest, options: RequestOptions? = nil
    ) async throws -> CreateSCIMOrganizationRoleMappingResponse {
      try await client.createSCIMOrganizationRoleMapping(request, options: options)
    }

    public func deleteOrganizationRoleMapping(
      id: String, options: RequestOptions? = nil
    ) async throws -> DeleteSCIMOrganizationRoleMappingResponse {
      try await client.deleteSCIMOrganizationRoleMapping(id: id, options: options)
    }

    public func listGroups(
      offset: Int? = nil, limit: Int? = nil, displayName: String? = nil, externalID: String? = nil,
      options: RequestOptions? = nil
    ) async throws -> ListSCIMGroupsResponse {
      try await client.listSCIMGroups(
        offset: offset, limit: limit, displayName: displayName, externalID: externalID,
        options: options)
    }

    public func listGroupMappings(
      offset: Int? = nil, limit: Int? = nil, options: RequestOptions? = nil
    ) async throws -> ListSCIMGroupMappingsResponse {
      try await client.listSCIMGroupMappings(offset: offset, limit: limit, options: options)
    }

    public func getGroupMapping(
      id: String, options: RequestOptions? = nil
    ) async throws -> SCIMGroupMappingResponse {
      try await client.getSCIMGroupMapping(id: id, options: options)
    }

    public func createGroupMapping(
      _ request: CreateSCIMGroupMappingRequest, options: RequestOptions? = nil
    ) async throws -> SCIMGroupMappingResponse {
      try await client.createSCIMGroupMapping(request, options: options)
    }

    public func updateGroupMapping(
      id: String, _ request: UpdateSCIMGroupMappingRequest, options: RequestOptions? = nil
    ) async throws -> SCIMGroupMappingResponse {
      try await client.updateSCIMGroupMapping(id: id, request, options: options)
    }

    public func deleteGroupMapping(
      id: String, keepMembers: Bool, options: RequestOptions? = nil
    ) async throws -> DeleteSCIMGroupMappingResponse {
      try await client.deleteSCIMGroupMapping(id: id, keepMembers: keepMembers, options: options)
    }

    public func createSyncJob(
      options: RequestOptions? = nil
    ) async throws -> SCIMSyncJobResponse {
      try await client.createSCIMSyncJob(options: options)
    }

    public func getSyncJob(
      id: String, options: RequestOptions? = nil
    ) async throws -> SCIMSyncJobResponse {
      try await client.getSCIMSyncJob(id: id, options: options)
    }
  }
}
