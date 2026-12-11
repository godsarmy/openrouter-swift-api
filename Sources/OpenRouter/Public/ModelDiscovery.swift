/// Model-level audio capabilities and the capabilities of each provider endpoint.
public struct AudioDiscoveryModel: Decodable, Sendable, Equatable {
  public let id: String
  public let name: String
  public let description: String
  public let created: Int
  public let inputModalities: [DiscoveryModality]
  public let outputModalities: [DiscoveryModality]
  public let endpoints: [Endpoint]

  private enum CodingKeys: String, CodingKey {
    case id, name, description, created, endpoints
    case inputModalities = "input_modalities"
    case outputModalities = "output_modalities"
  }

  public struct Endpoint: Decodable, Sendable, Equatable {
    public let providerName: String
    public let providerSlug: String
    public let inputModalities: [DiscoveryModality]
    public let outputModalities: [DiscoveryModality]

    private enum CodingKeys: String, CodingKey {
      case providerName = "provider_name"
      case providerSlug = "provider_slug"
      case inputModalities = "input_modalities"
      case outputModalities = "output_modalities"
    }
  }
}

public struct AudioDiscoveryResponse: Decodable, Sendable, Equatable {
  public let data: [AudioDiscoveryModel]
}

/// A modality descriptor with its original payload, including provider-specific fields.
public struct DiscoveryModality: Decodable, Sendable, Equatable {
  public let type: String
  public let supportedInputs: [String: JSONValue]?
  public let supportedParameters: [String: JSONValue]?
  public let passthroughParameters: [String: JSONValue]?
  public let rawPayload: JSONValue

  private enum CodingKeys: String, CodingKey {
    case type
    case supportedInputs = "supported_inputs"
    case supportedParameters = "supported_parameters"
    case passthroughParameters = "passthrough_parameters"
  }

  public init(from decoder: Decoder) throws {
    let fields = try decoder.container(keyedBy: CodingKeys.self)
    type = try fields.decode(String.self, forKey: .type)
    supportedInputs = try fields.decodeIfPresent([String: JSONValue].self, forKey: .supportedInputs)
    supportedParameters = try fields.decodeIfPresent(
      [String: JSONValue].self, forKey: .supportedParameters)
    passthroughParameters = try fields.decodeIfPresent(
      [String: JSONValue].self, forKey: .passthroughParameters)
    rawPayload = try JSONValue(from: decoder)
  }
}

public struct RerankModelsResponse: Decodable, Sendable, Equatable {
  public let data: [RerankDiscoveryModel]
  public let totalCount: Int
  public let links: Links

  private enum CodingKeys: String, CodingKey {
    case data, links
    case totalCount = "total_count"
  }

  public struct Links: Decodable, Sendable, Equatable {
    public let next: String?
  }
}

public struct RerankDiscoveryModel: Decodable, Sendable, Equatable {
  public let model: OpenRouterModel
  public let inputModalities: [DiscoveryModality]?
  public let outputModalities: [DiscoveryModality]?
  public let rawPayload: JSONValue

  public var id: String { model.id }

  private enum CodingKeys: String, CodingKey {
    case inputModalities = "input_modalities"
    case outputModalities = "output_modalities"
  }

  public init(from decoder: Decoder) throws {
    model = try OpenRouterModel(from: decoder)
    let fields = try decoder.container(keyedBy: CodingKeys.self)
    inputModalities = try fields.decodeIfPresent([DiscoveryModality].self, forKey: .inputModalities)
    outputModalities = try fields.decodeIfPresent(
      [DiscoveryModality].self, forKey: .outputModalities)
    rawPayload = try JSONValue(from: decoder)
  }
}
