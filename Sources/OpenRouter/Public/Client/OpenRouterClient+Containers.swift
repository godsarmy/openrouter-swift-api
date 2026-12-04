import Foundation

extension OpenRouterClient {
  /// Lists files for a canonical container ID. Continue with the response's `lastID` while
  /// `hasMore` is true, including when the server returns an empty page.
  public func listContainerFiles(
    containerID: String, limit: Int? = nil, after: String? = nil, options: RequestOptions? = nil
  ) async throws -> ContainerFileListResponse {
    var queryItems: [URLQueryItem] = []
    if let limit { queryItems.append(.init(name: "limit", value: String(limit))) }
    if let after { queryItems.append(.init(name: "after", value: after)) }
    return try await transport.get(
      path: .preEscaped(containerFilesPath(containerID)), queryItems: queryItems,
      responseType: ContainerFileListResponse.self, options: options)
  }

  public func getContainerFile(
    containerID: String, fileID: String, options: RequestOptions? = nil
  ) async throws -> ContainerFile {
    try await transport.get(
      path: .preEscaped(containerFilesPath(containerID, fileID: fileID)),
      responseType: ContainerFile.self, options: options)
  }

  /// Buffers the raw file bytes and preserves the response content type.
  public func downloadContainerFileContent(
    containerID: String, fileID: String, options: RequestOptions? = nil
  ) async throws -> FileContentDownload {
    let response = try await transport.getData(
      path: .preEscaped(containerFilesPath(containerID, fileID: fileID) + "/content"),
      accept: "application/octet-stream", options: options)
    return .init(data: response.data, contentType: response.contentType)
  }

  /// Copies the file into durable Files storage and counts against the workspace storage quota.
  public func promoteContainerFile(
    containerID: String, fileID: String, options: RequestOptions? = nil
  ) async throws -> FileMetadata {
    try await transport.post(
      path: .preEscaped(containerFilesPath(containerID, fileID: fileID) + "/promote"),
      responseType: FileMetadata.self, options: options)
  }

  private func containerFilesPath(_ containerID: String, fileID: String? = nil) -> String {
    let path = "containers/\(escapePathSegment(containerID))/files"
    guard let fileID else { return path }
    return "\(path)/\(escapePathSegment(fileID))"
  }

  public var containers: ContainersResource { ContainersResource(client: self) }

  public struct ContainersResource: Sendable {
    fileprivate let client: OpenRouterClient

    public var files: FilesResource { FilesResource(client: client) }

    public struct FilesResource: Sendable {
      fileprivate let client: OpenRouterClient

      public func list(
        containerID: String, limit: Int? = nil, after: String? = nil, options: RequestOptions? = nil
      ) async throws -> ContainerFileListResponse {
        try await client.listContainerFiles(
          containerID: containerID, limit: limit, after: after, options: options)
      }

      public func get(
        containerID: String, fileID: String, options: RequestOptions? = nil
      ) async throws -> ContainerFile {
        try await client.getContainerFile(
          containerID: containerID, fileID: fileID, options: options)
      }

      public func content(
        containerID: String, fileID: String, options: RequestOptions? = nil
      ) async throws -> FileContentDownload {
        try await client.downloadContainerFileContent(
          containerID: containerID, fileID: fileID, options: options)
      }

      /// Copies a file to durable storage and counts against the workspace storage quota.
      public func promote(
        containerID: String, fileID: String, options: RequestOptions? = nil
      ) async throws -> FileMetadata {
        try await client.promoteContainerFile(
          containerID: containerID, fileID: fileID, options: options)
      }
    }
  }
}
