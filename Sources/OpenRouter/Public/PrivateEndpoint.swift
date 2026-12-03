import Foundation

/// A nullable field that can be omitted, assigned, or explicitly cleared.
public enum PrivateEndpointField<Value: Codable & Sendable & Equatable>: Sendable, Equatable {
  case unchanged
  case value(Value)
  case null
}

extension KeyedEncodingContainer {
  fileprivate mutating func encodeField<Value>(
    _ field: PrivateEndpointField<Value>, forKey key: Key
  ) throws {
    switch field {
    case .unchanged: break
    case .value(let value): try encode(value, forKey: key)
    case .null: try encodeNil(forKey: key)
    }
  }
}

extension KeyedDecodingContainer {
  fileprivate func decodeField<Value>(forKey key: Key) throws -> PrivateEndpointField<Value> {
    guard contains(key) else { return .unchanged }
    if try decodeNil(forKey: key) { return .null }
    return .value(try decode(Value.self, forKey: key))
  }
}

/// USD per token, represented with decimal strings.
public struct PrivateEndpointPricing: Codable, Sendable, Equatable {
  public var prompt: String
  public var completion: String
  public var cacheRead: String?
  public var cacheWrite: String?

  public init(
    prompt: String,
    completion: String,
    cacheRead: String? = nil,
    cacheWrite: String? = nil
  ) {
    self.prompt = prompt
    self.completion = completion
    self.cacheRead = cacheRead
    self.cacheWrite = cacheWrite
  }

  private enum CodingKeys: String, CodingKey {
    case prompt
    case completion
    case cacheRead = "cache_read"
    case cacheWrite = "cache_write"
  }
}

public struct ValidatePrivateEndpointRequest: Codable, Sendable, Equatable {
  public var workspaceID: String

  public init(
    workspaceID: String
  ) {
    self.workspaceID = workspaceID
  }

  private enum CodingKeys: String, CodingKey {
    case workspaceID = "workspace_id"
  }
}

public struct CreatePrivateEndpointRequest: Encodable, Sendable, Equatable {
  public var modelPermaslug: String
  public var providerSlug: String
  public var upstreamModelID: String
  public var baseURL: String?
  public var declaredZDR: PrivateEndpointField<Bool>
  public var declaredRegion: PrivateEndpointField<String>
  public var pricing: PrivateEndpointPricing?
  public var declaredParameters: [String]?
  public var settings: PrivateEndpointSettings?
  public var activate: ValidatePrivateEndpointRequest?

  public init(
    modelPermaslug: String,
    providerSlug: String,
    upstreamModelID: String,
    baseURL: String? = nil,
    declaredZDR: PrivateEndpointField<Bool> = .unchanged,
    declaredRegion: PrivateEndpointField<String> = .unchanged,
    pricing: PrivateEndpointPricing? = nil,
    declaredParameters: [String]? = nil,
    settings: PrivateEndpointSettings? = nil,
    activate: ValidatePrivateEndpointRequest? = nil
  ) {
    self.modelPermaslug = modelPermaslug
    self.providerSlug = providerSlug
    self.upstreamModelID = upstreamModelID
    self.baseURL = baseURL
    self.declaredZDR = declaredZDR
    self.declaredRegion = declaredRegion
    self.pricing = pricing
    self.declaredParameters = declaredParameters
    self.settings = settings
    self.activate = activate
  }

  private enum CodingKeys: String, CodingKey {
    case modelPermaslug = "model_permaslug"
    case providerSlug = "provider_slug"
    case upstreamModelID = "upstream_model_id"
    case baseURL = "base_url"
    case declaredZDR = "declared_zdr"
    case declaredRegion = "declared_region"
    case pricing
    case declaredParameters = "declared_parameters"
    case settings
    case activate
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(modelPermaslug, forKey: .modelPermaslug)
    try container.encode(providerSlug, forKey: .providerSlug)
    try container.encode(upstreamModelID, forKey: .upstreamModelID)
    try container.encodeIfPresent(baseURL, forKey: .baseURL)
    try container.encodeField(declaredZDR, forKey: .declaredZDR)
    try container.encodeField(declaredRegion, forKey: .declaredRegion)
    try container.encodeIfPresent(pricing, forKey: .pricing)
    try container.encodeIfPresent(declaredParameters, forKey: .declaredParameters)
    try container.encodeIfPresent(settings, forKey: .settings)
    try container.encodeIfPresent(activate, forKey: .activate)
  }
}

public struct UpdatePrivateEndpointRequest: Encodable, Sendable, Equatable {
  public var upstreamModelID: String?
  public var baseURL: String?
  public var declaredZDR: PrivateEndpointField<Bool>
  public var declaredRegion: PrivateEndpointField<String>
  public var pricing: PrivateEndpointPricing?
  public var declaredParameters: [String]?
  public var settings: PrivateEndpointSettings?

  public init(
    upstreamModelID: String? = nil,
    baseURL: String? = nil,
    declaredZDR: PrivateEndpointField<Bool> = .unchanged,
    declaredRegion: PrivateEndpointField<String> = .unchanged,
    pricing: PrivateEndpointPricing? = nil,
    declaredParameters: [String]? = nil,
    settings: PrivateEndpointSettings? = nil
  ) {
    self.upstreamModelID = upstreamModelID
    self.baseURL = baseURL
    self.declaredZDR = declaredZDR
    self.declaredRegion = declaredRegion
    self.pricing = pricing
    self.declaredParameters = declaredParameters
    self.settings = settings
  }

  private enum CodingKeys: String, CodingKey {
    case upstreamModelID = "upstream_model_id"
    case baseURL = "base_url"
    case declaredZDR = "declared_zdr"
    case declaredRegion = "declared_region"
    case pricing
    case declaredParameters = "declared_parameters"
    case settings
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encodeIfPresent(upstreamModelID, forKey: .upstreamModelID)
    try container.encodeIfPresent(baseURL, forKey: .baseURL)
    try container.encodeField(declaredZDR, forKey: .declaredZDR)
    try container.encodeField(declaredRegion, forKey: .declaredRegion)
    try container.encodeIfPresent(pricing, forKey: .pricing)
    try container.encodeIfPresent(declaredParameters, forKey: .declaredParameters)
    try container.encodeIfPresent(settings, forKey: .settings)
  }
}

/// Capability and routing overrides. Nullable fields support explicit resets in updates.
public struct PrivateEndpointSettings: Codable, Sendable, Equatable {
  public var contextLength: PrivateEndpointField<Int>
  public var maxPromptTokens: PrivateEndpointField<Int>
  public var maxCompletionTokens: PrivateEndpointField<Int>
  public var quantization: String?
  public var reasoning: PrivateEndpointReasoningSettings?
  public var inputs: PrivateEndpointInputSettings?
  public var toolChoice: PrivateEndpointToolChoiceSettings?
  public var excludedParameters: [String]?
  public var completions: PrivateEndpointCompletionSettings?
  public var promptCaching: PrivateEndpointPromptCachingSettings?

  public init(
    contextLength: PrivateEndpointField<Int> = .unchanged,
    maxPromptTokens: PrivateEndpointField<Int> = .unchanged,
    maxCompletionTokens: PrivateEndpointField<Int> = .unchanged,
    quantization: String? = nil,
    reasoning: PrivateEndpointReasoningSettings? = nil,
    inputs: PrivateEndpointInputSettings? = nil,
    toolChoice: PrivateEndpointToolChoiceSettings? = nil,
    excludedParameters: [String]? = nil,
    completions: PrivateEndpointCompletionSettings? = nil,
    promptCaching: PrivateEndpointPromptCachingSettings? = nil
  ) {
    self.contextLength = contextLength
    self.maxPromptTokens = maxPromptTokens
    self.maxCompletionTokens = maxCompletionTokens
    self.quantization = quantization
    self.reasoning = reasoning
    self.inputs = inputs
    self.toolChoice = toolChoice
    self.excludedParameters = excludedParameters
    self.completions = completions
    self.promptCaching = promptCaching
  }

  private enum CodingKeys: String, CodingKey {
    case contextLength = "context_length"
    case maxPromptTokens = "max_prompt_tokens"
    case maxCompletionTokens = "max_completion_tokens"
    case quantization
    case reasoning
    case inputs
    case toolChoice = "tool_choice"
    case excludedParameters = "excluded_parameters"
    case completions
    case promptCaching = "prompt_caching"
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encodeField(contextLength, forKey: .contextLength)
    try container.encodeField(maxPromptTokens, forKey: .maxPromptTokens)
    try container.encodeField(maxCompletionTokens, forKey: .maxCompletionTokens)
    try container.encodeIfPresent(quantization, forKey: .quantization)
    try container.encodeIfPresent(reasoning, forKey: .reasoning)
    try container.encodeIfPresent(inputs, forKey: .inputs)
    try container.encodeIfPresent(toolChoice, forKey: .toolChoice)
    try container.encodeIfPresent(excludedParameters, forKey: .excludedParameters)
    try container.encodeIfPresent(completions, forKey: .completions)
    try container.encodeIfPresent(promptCaching, forKey: .promptCaching)
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    contextLength = try container.decodeField(forKey: .contextLength)
    maxPromptTokens = try container.decodeField(forKey: .maxPromptTokens)
    maxCompletionTokens = try container.decodeField(forKey: .maxCompletionTokens)
    quantization = try container.decodeIfPresent(String.self, forKey: .quantization)
    reasoning = try container.decodeIfPresent(
      PrivateEndpointReasoningSettings.self, forKey: .reasoning)
    inputs = try container.decodeIfPresent(PrivateEndpointInputSettings.self, forKey: .inputs)
    toolChoice = try container.decodeIfPresent(
      PrivateEndpointToolChoiceSettings.self, forKey: .toolChoice)
    excludedParameters = try container.decodeIfPresent([String].self, forKey: .excludedParameters)
    completions = try container.decodeIfPresent(
      PrivateEndpointCompletionSettings.self, forKey: .completions)
    promptCaching = try container.decodeIfPresent(
      PrivateEndpointPromptCachingSettings.self, forKey: .promptCaching)
  }
}

public struct PrivateEndpointReasoningSettings: Codable, Sendable, Equatable {
  public var supported: Bool?
  public var returnMechanism: PrivateEndpointField<String>

  public init(
    supported: Bool? = nil,
    returnMechanism: PrivateEndpointField<String> = .unchanged
  ) {
    self.supported = supported
    self.returnMechanism = returnMechanism
  }

  private enum CodingKeys: String, CodingKey {
    case supported
    case returnMechanism = "return_mechanism"
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encodeIfPresent(supported, forKey: .supported)
    try container.encodeField(returnMechanism, forKey: .returnMechanism)
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    supported = try container.decodeIfPresent(Bool.self, forKey: .supported)
    returnMechanism = try container.decodeField(forKey: .returnMechanism)
  }
}

public struct PrivateEndpointInputSettings: Codable, Sendable, Equatable {
  public var imageURLs: PrivateEndpointField<Bool>
  public var base64Images: PrivateEndpointField<Bool>
  public var fileURLs: PrivateEndpointField<Bool>
  public var base64Files: PrivateEndpointField<Bool>
  public var audio: PrivateEndpointField<Bool>

  public init(
    imageURLs: PrivateEndpointField<Bool> = .unchanged,
    base64Images: PrivateEndpointField<Bool> = .unchanged,
    fileURLs: PrivateEndpointField<Bool> = .unchanged,
    base64Files: PrivateEndpointField<Bool> = .unchanged,
    audio: PrivateEndpointField<Bool> = .unchanged
  ) {
    self.imageURLs = imageURLs
    self.base64Images = base64Images
    self.fileURLs = fileURLs
    self.base64Files = base64Files
    self.audio = audio
  }

  private enum CodingKeys: String, CodingKey {
    case imageURLs = "image_urls"
    case base64Images = "base64_images"
    case fileURLs = "file_urls"
    case base64Files = "base64_files"
    case audio
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encodeField(imageURLs, forKey: .imageURLs)
    try container.encodeField(base64Images, forKey: .base64Images)
    try container.encodeField(fileURLs, forKey: .fileURLs)
    try container.encodeField(base64Files, forKey: .base64Files)
    try container.encodeField(audio, forKey: .audio)
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    imageURLs = try container.decodeField(forKey: .imageURLs)
    base64Images = try container.decodeField(forKey: .base64Images)
    fileURLs = try container.decodeField(forKey: .fileURLs)
    base64Files = try container.decodeField(forKey: .base64Files)
    audio = try container.decodeField(forKey: .audio)
  }
}

public struct PrivateEndpointToolChoiceSettings: Codable, Sendable, Equatable {
  public var none: Bool?
  public var auto: Bool?
  public var required: Bool?
  public var function: Bool?

  public init(
    none: Bool? = nil,
    auto: Bool? = nil,
    required: Bool? = nil,
    function: Bool? = nil
  ) {
    self.none = none
    self.auto = auto
    self.required = required
    self.function = function
  }
}

public struct PrivateEndpointCompletionSettings: Codable, Sendable, Equatable {
  public var chat: PrivateEndpointField<Bool>
  public var text: PrivateEndpointField<Bool>

  public init(
    chat: PrivateEndpointField<Bool> = .unchanged,
    text: PrivateEndpointField<Bool> = .unchanged
  ) {
    self.chat = chat
    self.text = text
  }

  private enum CodingKeys: String, CodingKey {
    case chat
    case text
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encodeField(chat, forKey: .chat)
    try container.encodeField(text, forKey: .text)
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    chat = try container.decodeField(forKey: .chat)
    text = try container.decodeField(forKey: .text)
  }
}

public struct PrivateEndpointPromptCachingSettings: Codable, Sendable, Equatable {
  public var cacheControl: Bool?
  public var promptCacheKey: Bool?

  public init(
    cacheControl: Bool? = nil,
    promptCacheKey: Bool? = nil
  ) {
    self.cacheControl = cacheControl
    self.promptCacheKey = promptCacheKey
  }

  private enum CodingKeys: String, CodingKey {
    case cacheControl = "cache_control"
    case promptCacheKey = "prompt_cache_key"
  }
}

public struct PrivateEndpointSummary: Codable, Sendable, Equatable {
  public let id: String
  public let status: String
  public let modelPermaslug: String
  public let modelSlug: String?
  public let modelName: String?
  public let providerName: String
  public let createdAt: String

  private enum CodingKeys: String, CodingKey {
    case id
    case status
    case modelPermaslug = "model_permaslug"
    case modelSlug = "model_slug"
    case modelName = "model_name"
    case providerName = "provider_name"
    case createdAt = "created_at"
  }
}

public struct ManagedPrivateEndpoint: Codable, Sendable, Equatable {
  public let id: String
  public let status: String
  public let modelPermaslug: String
  public let modelSlug: String?
  public let modelName: String?
  public let providerName: String
  public let createdAt: String
  public let declaredZDR: Bool?
  public let declaredRegion: String?
  public let maxCompletionTokens: Int?

  private enum CodingKeys: String, CodingKey {
    case id
    case status
    case modelPermaslug = "model_permaslug"
    case modelSlug = "model_slug"
    case modelName = "model_name"
    case providerName = "provider_name"
    case createdAt = "created_at"
    case declaredZDR = "declared_zdr"
    case declaredRegion = "declared_region"
    case maxCompletionTokens = "max_completion_tokens"
  }
}

public struct PrivateEndpoint: Codable, Sendable, Equatable {
  public let id: String
  public let status: String
  public let modelPermaslug: String
  public let modelSlug: String?
  public let modelName: String?
  public let providerName: String
  public let providerSlug: String?
  public let baseURL: String?
  public let upstreamModelID: String
  public let declaredZDR: Bool?
  public let declaredRegion: String?
  public let maxCompletionTokens: Int?
  public let pricing: PrivateEndpointPricing
  public let testedParameters: [String]?
  public let declaredParameters: [String]?
  public let settings: PrivateEndpointSettings?

  private enum CodingKeys: String, CodingKey {
    case id
    case status
    case modelPermaslug = "model_permaslug"
    case modelSlug = "model_slug"
    case modelName = "model_name"
    case providerName = "provider_name"
    case providerSlug = "provider_slug"
    case baseURL = "base_url"
    case upstreamModelID = "upstream_model_id"
    case declaredZDR = "declared_zdr"
    case declaredRegion = "declared_region"
    case maxCompletionTokens = "max_completion_tokens"
    case pricing
    case testedParameters = "tested_parameters"
    case declaredParameters = "declared_parameters"
    case settings
  }
}

public struct PrivateEndpointCheck: Codable, Sendable, Equatable {
  public let name: String
  public let passed: Bool
  public let reason: String?
  public let actualModel: String?
  public let upstreamMessage: String?
  public let upstreamStatus: Int?

  private enum CodingKeys: String, CodingKey {
    case name
    case passed
    case reason
    case actualModel = "actual_model"
    case upstreamMessage = "upstream_message"
    case upstreamStatus = "upstream_status"
  }
}

public struct PrivateEndpointParameterCheck: Codable, Sendable, Equatable {
  public let parameter: String
  public let supported: Bool
}

public struct PrivateEndpointValidation: Codable, Sendable, Equatable {
  public let passed: Bool
  public let checks: [PrivateEndpointCheck]
  public let parameters: [PrivateEndpointParameterCheck]?
}

public struct PrivateEndpointDeletion: Codable, Sendable, Equatable {
  public let id: String
}

public struct ListPrivateEndpointsResponse: Codable, Sendable, Equatable {
  public let data: [PrivateEndpointSummary]
}

public struct ManagedPrivateEndpointResponse: Codable, Sendable, Equatable {
  public let data: ManagedPrivateEndpoint
}

public struct PrivateEndpointResponse: Codable, Sendable, Equatable {
  public let data: PrivateEndpoint
}

public struct PrivateEndpointValidationResponse: Codable, Sendable, Equatable {
  public let data: PrivateEndpointValidation
}

public struct DeletePrivateEndpointResponse: Codable, Sendable, Equatable {
  public let data: PrivateEndpointDeletion
}

/// The draft and diagnostics returned when create succeeds but activation fails.
public struct CreatePrivateEndpointValidationFailure: Decodable, Sendable, Equatable {
  public let endpoint: ManagedPrivateEndpoint
  public let validation: PrivateEndpointValidation?
}

extension OpenRouterError {
  /// A retained draft from a create-and-activate request that returned HTTP 422.
  public var privateEndpointValidationFailure: CreatePrivateEndpointValidationFailure? {
    guard case .apiError(422, _, _, let rawBody?) = self else { return nil }

    struct Envelope: Decodable {
      let data: CreatePrivateEndpointValidationFailure
    }

    return try? JSONDecoder().decode(Envelope.self, from: Data(rawBody.utf8)).data
  }
}
