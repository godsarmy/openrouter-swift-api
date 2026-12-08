public struct DecisionsRequest: Encodable, Sendable {
  public let model: String
  public let state: JSONValue
  public let questions: [String: DecisionsQuestion]
  public let assets: [String: DecisionsImageAsset]?
  public let provider: ProviderPreferences?
  public let sessionID: String?
  public let trace: [String: JSONValue]?
  public let user: String?

  public init(
    model: String, state: JSONValue, questions: [String: DecisionsQuestion],
    assets: [String: DecisionsImageAsset]? = nil, provider: ProviderPreferences? = nil,
    sessionID: String? = nil, trace: [String: JSONValue]? = nil, user: String? = nil
  ) {
    self.model = model
    self.state = state
    self.questions = questions
    self.assets = assets
    self.provider = provider
    self.sessionID = sessionID
    self.trace = trace
    self.user = user
  }

  private enum CodingKeys: String, CodingKey {
    case model, state, questions, assets, provider, trace, user
    case sessionID = "session_id"
  }
}

public enum DecisionsQuestion: Encodable, Sendable {
  case noul(instructions: JSONValue? = nil, criteria: DecisionsNoulCriteria? = nil)
  case choice(criteria: [String: JSONValue], instructions: JSONValue? = nil)
  case score(criteria: [JSONValue], instructions: JSONValue? = nil)
  case box(instructions: JSONValue)

  private enum CodingKeys: String, CodingKey {
    case type, instructions, criteria
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    switch self {
    case .noul(let instructions, let criteria):
      try container.encode("noul", forKey: .type)
      try container.encodeIfPresent(instructions, forKey: .instructions)
      try container.encodeIfPresent(criteria, forKey: .criteria)
    case .choice(let criteria, let instructions):
      try container.encode("choice", forKey: .type)
      try container.encode(criteria, forKey: .criteria)
      try container.encodeIfPresent(instructions, forKey: .instructions)
    case .score(let criteria, let instructions):
      try container.encode("score", forKey: .type)
      try container.encode(criteria, forKey: .criteria)
      try container.encodeIfPresent(instructions, forKey: .instructions)
    case .box(let instructions):
      try container.encode("box", forKey: .type)
      try container.encode(instructions, forKey: .instructions)
    }
  }
}

public struct DecisionsNoulCriteria: Encodable, Sendable {
  public let whenTrue: JSONValue?
  public let whenFalse: JSONValue?

  public init(whenTrue: JSONValue? = nil, whenFalse: JSONValue? = nil) {
    self.whenTrue = whenTrue
    self.whenFalse = whenFalse
  }

  private enum CodingKeys: String, CodingKey {
    case whenTrue = "true"
    case whenFalse = "false"
  }
}

public struct DecisionsImageAsset: Encodable, Sendable {
  public let type = "image"
  public let format: String
  public let dataBase64: String

  public init(format: String, dataBase64: String) {
    self.format = format
    self.dataBase64 = dataBase64
  }

  private enum CodingKeys: String, CodingKey {
    case type, format
    case dataBase64 = "data_base64"
  }
}

public enum DecisionsAnswer: Decodable, Sendable, Equatable {
  case noul(Double, confidence: Double?)
  case choice(String, confidence: Double?, probabilities: [String: Double]?)
  case score(
    Double, confidence: Double?, probabilities: [String: Double]?, legend: [String: JSONValue]?)
  case box(DecisionsBox, confidence: Double?)
  case refusal
  case unknown(JSONValue)

  private enum CodingKeys: String, CodingKey {
    case type, noul, choice, score, box, confidence, probabilities, legend
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    switch try container.decode(String.self, forKey: .type) {
    case "noul":
      self = .noul(
        try container.decode(Double.self, forKey: .noul),
        confidence: try container.decodeIfPresent(Double.self, forKey: .confidence))
    case "choice":
      self = .choice(
        try container.decode(String.self, forKey: .choice),
        confidence: try container.decodeIfPresent(Double.self, forKey: .confidence),
        probabilities: try container.decodeIfPresent([String: Double].self, forKey: .probabilities))
    case "score":
      self = .score(
        try container.decode(Double.self, forKey: .score),
        confidence: try container.decodeIfPresent(Double.self, forKey: .confidence),
        probabilities: try container.decodeIfPresent([String: Double].self, forKey: .probabilities),
        legend: try container.decodeIfPresent([String: JSONValue].self, forKey: .legend))
    case "box":
      self = .box(
        try container.decode(DecisionsBox.self, forKey: .box),
        confidence: try container.decodeIfPresent(Double.self, forKey: .confidence))
    case "refusal":
      self = .refusal
    default:
      self = .unknown(try JSONValue(from: decoder))
    }
  }
}

public struct DecisionsBox: Decodable, Sendable, Equatable {
  public let top: Double
  public let bottom: Double
  public let left: Double
  public let right: Double
}

public struct DecisionsResponse: Decodable, Sendable, Equatable {
  public let id: String?
  public let model: String
  public let provider: String?
  public let answers: [String: DecisionsAnswer]
  public let usage: DecisionsUsage
  public let annotations: [DecisionsAnnotation]?
}

public struct DecisionsUsage: Decodable, Sendable, Equatable {
  public let inputTokens: Int
  public let outputTokens: Int
  public let cost: Double?
  public let costDetails: CostDetails?
  public let inputTokensDetails: InputTokensDetails?
  public let isBYOK: Bool?

  private enum CodingKeys: String, CodingKey {
    case cost
    case inputTokens = "input_tokens"
    case outputTokens = "output_tokens"
    case costDetails = "cost_details"
    case inputTokensDetails = "input_tokens_details"
    case isBYOK = "is_byok"
  }

  public struct CostDetails: Decodable, Sendable, Equatable {
    public let upstreamInferenceCost: Double?
    public let upstreamInferencePromptCost: Double
    public let upstreamInferenceCompletionsCost: Double
    public let serverToolCost: Double?

    private enum CodingKeys: String, CodingKey {
      case upstreamInferenceCost = "upstream_inference_cost"
      case upstreamInferencePromptCost = "upstream_inference_prompt_cost"
      case upstreamInferenceCompletionsCost = "upstream_inference_completions_cost"
      case serverToolCost = "server_tool_cost"
    }
  }

  public struct InputTokensDetails: Decodable, Sendable, Equatable {
    public let cachedTokens: Int

    private enum CodingKeys: String, CodingKey {
      case cachedTokens = "cached_tokens"
    }
  }
}

public struct DecisionsAnnotation: Decodable, Sendable, Equatable {
  public let type: String
  public let urlCitation: URLCitation

  private enum CodingKeys: String, CodingKey {
    case type
    case urlCitation = "url_citation"
  }
}
