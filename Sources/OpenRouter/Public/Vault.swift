/// A write-only credential bound to exact hostnames.
public struct VaultSecretWriteRequest: Encodable, Sendable, CustomStringConvertible,
  CustomDebugStringConvertible, CustomReflectable
{
  private let value: String
  public let hosts: [String]

  public init(value: String, hosts: [String]) {
    self.value = value
    self.hosts = hosts
  }

  public var description: String { "VaultSecretWriteRequest(value: [REDACTED])" }
  public var debugDescription: String { description }
  public var customMirror: Mirror { Mirror(self, children: ["value": "[REDACTED]"]) }
}

public struct VaultSecretCopyRequest: Encodable, Sendable {
  public let names: [String]

  public init(names: [String]) {
    self.names = names
  }
}

/// Secret metadata. Older entries can have null host bindings or fingerprints.
public struct VaultSecret: Decodable, Sendable, Equatable {
  public let name: String
  public let hosts: [String]?
  public let fingerprint: String?
  public let createdAt: String

  private enum CodingKeys: String, CodingKey {
    case name, hosts, fingerprint
    case createdAt = "created_at"
  }
}

public struct VaultEffectiveSecret: Decodable, Sendable, Equatable {
  public let name: String
  public let hosts: [String]?
  public let fingerprint: String?
  public let createdAt: String
  /// The winning scope: intern, attached, or workspace.
  public let scope: String

  private enum CodingKeys: String, CodingKey {
    case name, hosts, fingerprint, scope
    case createdAt = "created_at"
  }
}

public struct VaultSecretResponse: Decodable, Sendable, Equatable {
  public let data: VaultSecret
}

public struct VaultSecretListResponse: Decodable, Sendable, Equatable {
  public let data: [VaultSecret]
  public let hasMore: Bool

  private enum CodingKeys: String, CodingKey {
    case data
    case hasMore = "has_more"
  }
}

public struct VaultEffectiveSecretListResponse: Decodable, Sendable, Equatable {
  public let data: [VaultEffectiveSecret]
  public let hasMore: Bool

  private enum CodingKeys: String, CodingKey {
    case data
    case hasMore = "has_more"
  }
}

public struct VaultSecretCopyResponse: Decodable, Sendable, Equatable {
  public let data: [VaultSecret]
}
