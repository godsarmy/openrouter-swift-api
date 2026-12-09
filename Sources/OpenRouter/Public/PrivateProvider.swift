public struct PrivateProvider: Decodable, Sendable, Equatable {
  public let name: String
  public let slug: String
  public let displayName: String
  public let baseURL: String?
  public let createdAt: String

  private enum CodingKeys: String, CodingKey {
    case name, slug
    case displayName = "display_name"
    case baseURL = "base_url"
    case createdAt = "created_at"
  }
}

public struct CreatePrivateProviderRequest: Encodable, Sendable, Equatable {
  public let name: String
  public let slug: String?
  public let displayName: String?
  public let baseURL: String?

  public init(
    name: String, slug: String? = nil, displayName: String? = nil, baseURL: String? = nil
  ) {
    self.name = name
    self.slug = slug
    self.displayName = displayName
    self.baseURL = baseURL
  }

  private enum CodingKeys: String, CodingKey {
    case name, slug
    case displayName = "display_name"
    case baseURL = "base_url"
  }
}

/// Changes the supplied fields. OpenRouter requires at least one field in the request.
public struct UpdatePrivateProviderRequest: Encodable, Sendable, Equatable {
  public let displayName: String?
  public let baseURL: String?

  public init(displayName: String? = nil, baseURL: String? = nil) {
    self.displayName = displayName
    self.baseURL = baseURL
  }

  private enum CodingKeys: String, CodingKey {
    case displayName = "display_name"
    case baseURL = "base_url"
  }
}

public struct ListPrivateProvidersResponse: Decodable, Sendable, Equatable {
  public let data: [PrivateProvider]
}

public struct PrivateProviderResponse: Decodable, Sendable, Equatable {
  public let data: PrivateProvider
}

public struct DeletePrivateProviderResponse: Decodable, Sendable, Equatable {
  public let data: DeletedProvider

  public struct DeletedProvider: Decodable, Sendable, Equatable {
    public let slug: String
  }
}
