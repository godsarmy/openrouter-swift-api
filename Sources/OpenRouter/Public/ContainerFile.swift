/// Metadata for a file in a container's sandbox.
public struct ContainerFile: Decodable, Sendable, Equatable {
  public let id: String
  public let object: String
  public let containerID: String
  public let bytes: Int64
  /// Unix timestamp in seconds when the file was last synced.
  public let createdAt: Int64
  public let path: String
  public let source: String

  private enum CodingKeys: String, CodingKey {
    case id, object, bytes, path, source
    case containerID = "container_id"
    case createdAt = "created_at"
  }
}

public struct ContainerFileListResponse: Decodable, Sendable, Equatable {
  public let object: String
  public let data: [ContainerFile]
  public let firstID: String?
  /// Pass this cursor as `after` when `hasMore` is true, even when `data` is empty.
  public let lastID: String?
  public let hasMore: Bool

  private enum CodingKeys: String, CodingKey {
    case object, data
    case firstID = "first_id"
    case lastID = "last_id"
    case hasMore = "has_more"
  }
}
