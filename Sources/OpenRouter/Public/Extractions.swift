public struct ExtractionsRequest: Encodable, Sendable {
  public let model: String
  public let fields: [String: ExtractionField]
  public let state: String?
  public let assets: [String: ExtractionAsset]?
  public let provider: ProviderPreferences?
  public let referenceDate: String?
  public let sessionID: String?
  public let trace: [String: JSONValue]?
  public let user: String?

  public init(
    model: String, fields: [String: ExtractionField], state: String? = nil,
    assets: [String: ExtractionAsset]? = nil, provider: ProviderPreferences? = nil,
    referenceDate: String? = nil, sessionID: String? = nil, trace: [String: JSONValue]? = nil,
    user: String? = nil
  ) {
    self.model = model
    self.fields = fields
    self.state = state
    self.assets = assets
    self.provider = provider
    self.referenceDate = referenceDate
    self.sessionID = sessionID
    self.trace = trace
    self.user = user
  }

  private enum CodingKeys: String, CodingKey {
    case model
    case fields
    case state
    case assets
    case provider
    case referenceDate = "reference_date"
    case sessionID = "session_id"
    case trace
    case user
  }
}

public struct ExtractionAsset: Encodable, Sendable {
  public let format: Format
  public let dataBase64: String
  public let type: Kind?

  public init(format: Format, dataBase64: String, type: Kind? = nil) {
    self.format = format
    self.dataBase64 = dataBase64
    self.type = type
  }

  private enum CodingKeys: String, CodingKey {
    case format
    case dataBase64 = "data_base64"
    case type
  }
  public enum Format: String, Encodable, Sendable {
    case png, jpg, jpeg, webp, pdf
  }

  public enum Kind: String, Encodable, Sendable {
    case image, document
  }
}

/// An extraction value that may be a number or a string (for example, a date).
public enum ExtractionScalar: Codable, Sendable, Equatable {
  case number(Double)
  case string(String)

  public init(from decoder: Decoder) throws {
    let container = try decoder.singleValueContainer()
    if let number = try? container.decode(Double.self) {
      self = .number(number)
    } else {
      self = .string(try container.decode(String.self))
    }
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.singleValueContainer()
    switch self {
    case .number(let value): try container.encode(value)
    case .string(let value): try container.encode(value)
    }
  }
}

public enum ExtractionListItem: String, Encodable, Sendable {
  case text, number, date
}

public enum ExtractionScale: String, Encodable, Sendable {
  case linear, log
}

public enum ExtractionInterval: String, Encodable, Sendable {
  case step, minute, hour, day, week, month, quarter, year
}

public enum ExtractionField: Encodable, Sendable {
  case text(instructions: String? = nil, nullThreshold: Double? = nil, unit: String? = nil)
  case number(
    decimals: Int? = nil, instructions: String? = nil, integer: Bool? = nil,
    nullThreshold: Double? = nil, unit: String? = nil)
  case date(instructions: String? = nil, nullThreshold: Double? = nil, unit: String? = nil)
  case time(instructions: String? = nil, nullThreshold: Double? = nil, unit: String? = nil)
  case datetime(instructions: String? = nil, nullThreshold: Double? = nil, unit: String? = nil)
  case duration(
    decimals: Int? = nil, instructions: String? = nil, integer: Bool? = nil,
    nullThreshold: Double? = nil, unit: String? = nil)
  case list(
    items: ExtractionListItem, decimals: Int? = nil, instructions: String? = nil,
    integer: Bool? = nil, nullThreshold: Double? = nil, unit: String? = nil)
  case estimate(
    max: ExtractionScalar, min: ExtractionScalar, instructions: String? = nil,
    nullThreshold: Double? = nil, scale: ExtractionScale? = nil, step: ExtractionScalar? = nil,
    unit: String? = nil)
  case forecast(
    horizon: Int, interval: ExtractionInterval, max: ExtractionScalar, min: ExtractionScalar,
    instructions: String? = nil, nullThreshold: Double? = nil, scale: ExtractionScale? = nil,
    step: ExtractionScalar? = nil, unit: String? = nil)

  private enum CodingKeys: String, CodingKey {
    case type
    case instructions
    case nullThreshold = "null_threshold"
    case unit
    case decimals
    case integer
    case items
    case max
    case min
    case scale
    case step
    case horizon
    case interval
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    switch self {
    case .text(let instructions, let nullThreshold, let unit):
      try container.encode("text", forKey: .type)
      try container.encodeIfPresent(instructions, forKey: .instructions)
      try container.encodeIfPresent(nullThreshold, forKey: .nullThreshold)
      try container.encodeIfPresent(unit, forKey: .unit)
    case .number(let decimals, let instructions, let integer, let nullThreshold, let unit):
      try container.encode("number", forKey: .type)
      try container.encodeIfPresent(decimals, forKey: .decimals)
      try container.encodeIfPresent(instructions, forKey: .instructions)
      try container.encodeIfPresent(integer, forKey: .integer)
      try container.encodeIfPresent(nullThreshold, forKey: .nullThreshold)
      try container.encodeIfPresent(unit, forKey: .unit)
    case .date(let instructions, let nullThreshold, let unit):
      try container.encode("date", forKey: .type)
      try container.encodeIfPresent(instructions, forKey: .instructions)
      try container.encodeIfPresent(nullThreshold, forKey: .nullThreshold)
      try container.encodeIfPresent(unit, forKey: .unit)
    case .time(let instructions, let nullThreshold, let unit):
      try container.encode("time", forKey: .type)
      try container.encodeIfPresent(instructions, forKey: .instructions)
      try container.encodeIfPresent(nullThreshold, forKey: .nullThreshold)
      try container.encodeIfPresent(unit, forKey: .unit)
    case .datetime(let instructions, let nullThreshold, let unit):
      try container.encode("datetime", forKey: .type)
      try container.encodeIfPresent(instructions, forKey: .instructions)
      try container.encodeIfPresent(nullThreshold, forKey: .nullThreshold)
      try container.encodeIfPresent(unit, forKey: .unit)
    case .duration(let decimals, let instructions, let integer, let nullThreshold, let unit):
      try container.encode("duration", forKey: .type)
      try container.encodeIfPresent(decimals, forKey: .decimals)
      try container.encodeIfPresent(instructions, forKey: .instructions)
      try container.encodeIfPresent(integer, forKey: .integer)
      try container.encodeIfPresent(nullThreshold, forKey: .nullThreshold)
      try container.encodeIfPresent(unit, forKey: .unit)
    case .list(let items, let decimals, let instructions, let integer, let nullThreshold, let unit):
      try container.encode("list", forKey: .type)
      try container.encode(items, forKey: .items)
      try container.encodeIfPresent(decimals, forKey: .decimals)
      try container.encodeIfPresent(instructions, forKey: .instructions)
      try container.encodeIfPresent(integer, forKey: .integer)
      try container.encodeIfPresent(nullThreshold, forKey: .nullThreshold)
      try container.encodeIfPresent(unit, forKey: .unit)
    case .estimate(
      let max, let min, let instructions, let nullThreshold, let scale, let step, let unit):
      try container.encode("estimate", forKey: .type)
      try container.encode(max, forKey: .max)
      try container.encode(min, forKey: .min)
      try container.encodeIfPresent(instructions, forKey: .instructions)
      try container.encodeIfPresent(nullThreshold, forKey: .nullThreshold)
      try container.encodeIfPresent(scale, forKey: .scale)
      try container.encodeIfPresent(step, forKey: .step)
      try container.encodeIfPresent(unit, forKey: .unit)
    case .forecast(
      let horizon, let interval, let max, let min, let instructions, let nullThreshold, let scale,
      let step, let unit):
      try container.encode("forecast", forKey: .type)
      try container.encode(horizon, forKey: .horizon)
      try container.encode(interval, forKey: .interval)
      try container.encode(max, forKey: .max)
      try container.encode(min, forKey: .min)
      try container.encodeIfPresent(instructions, forKey: .instructions)
      try container.encodeIfPresent(nullThreshold, forKey: .nullThreshold)
      try container.encodeIfPresent(scale, forKey: .scale)
      try container.encodeIfPresent(step, forKey: .step)
      try container.encodeIfPresent(unit, forKey: .unit)
    }
  }
}

public enum ExtractionAnswer: Decodable, Sendable, Equatable {
  case text(ExtractionTextAnswer)
  case number(ExtractionNumberAnswer)
  case date(ExtractionTextAnswer)
  case time(ExtractionTextAnswer)
  case datetime(ExtractionTextAnswer)
  case duration(ExtractionDurationAnswer)
  case list(ExtractionListAnswer)
  case estimate(ExtractionEstimateAnswer)
  case forecast(ExtractionForecastAnswer)
  case unknown(JSONValue)

  private enum CodingKeys: String, CodingKey { case type }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    switch try container.decode(String.self, forKey: .type) {
    case "text": self = .text(try ExtractionTextAnswer(from: decoder))
    case "number": self = .number(try ExtractionNumberAnswer(from: decoder))
    case "date": self = .date(try ExtractionTextAnswer(from: decoder))
    case "time": self = .time(try ExtractionTextAnswer(from: decoder))
    case "datetime": self = .datetime(try ExtractionTextAnswer(from: decoder))
    case "duration": self = .duration(try ExtractionDurationAnswer(from: decoder))
    case "list": self = .list(try ExtractionListAnswer(from: decoder))
    case "estimate": self = .estimate(try ExtractionEstimateAnswer(from: decoder))
    case "forecast": self = .forecast(try ExtractionForecastAnswer(from: decoder))
    default: self = .unknown(try JSONValue(from: decoder))
    }
  }
}

public struct ExtractionTextAnswer: Decodable, Sendable, Equatable {
  public let confidence: Double?
  public let guess: String?
  public let pNull: Double?
  public let source: String?
  public let span: [Int]?
  public let spellConfidence: Double?
  public let value: String?

  private enum CodingKeys: String, CodingKey {
    case confidence
    case guess
    case pNull = "p_null"
    case source
    case span
    case spellConfidence = "spell_confidence"
    case value
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    confidence = try container.decodeIfPresent(Double.self, forKey: .confidence)
    guess = try container.decodeIfPresent(String.self, forKey: .guess)
    pNull = try container.decodeIfPresent(Double.self, forKey: .pNull)
    source = try container.decodeIfPresent(String.self, forKey: .source)
    span = try container.decodeIfPresent([Int].self, forKey: .span)
    spellConfidence = try container.decodeIfPresent(Double.self, forKey: .spellConfidence)
    value = try container.decode(String?.self, forKey: .value)
  }
}

public struct ExtractionNumberAnswer: Decodable, Sendable, Equatable {
  public let confidence: Double?
  public let guess: Double?
  public let pNull: Double?
  public let source: String?
  public let span: [Int]?
  public let spellConfidence: Double?
  public let value: Double?

  private enum CodingKeys: String, CodingKey {
    case confidence
    case guess
    case pNull = "p_null"
    case source
    case span
    case spellConfidence = "spell_confidence"
    case value
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    confidence = try container.decodeIfPresent(Double.self, forKey: .confidence)
    guess = try container.decodeIfPresent(Double.self, forKey: .guess)
    pNull = try container.decodeIfPresent(Double.self, forKey: .pNull)
    source = try container.decodeIfPresent(String.self, forKey: .source)
    span = try container.decodeIfPresent([Int].self, forKey: .span)
    spellConfidence = try container.decodeIfPresent(Double.self, forKey: .spellConfidence)
    value = try container.decode(Double?.self, forKey: .value)
  }
}

public struct ExtractionDurationAnswer: Decodable, Sendable, Equatable {
  public let confidence: Double?
  public let guess: Double?
  public let pNull: Double?
  public let source: String?
  public let span: [Int]?
  public let spellConfidence: Double?
  public let unit: String?
  public let value: Double?

  private enum CodingKeys: String, CodingKey {
    case confidence
    case guess
    case pNull = "p_null"
    case source
    case span
    case spellConfidence = "spell_confidence"
    case unit
    case value
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    confidence = try container.decodeIfPresent(Double.self, forKey: .confidence)
    guess = try container.decodeIfPresent(Double.self, forKey: .guess)
    pNull = try container.decodeIfPresent(Double.self, forKey: .pNull)
    source = try container.decodeIfPresent(String.self, forKey: .source)
    span = try container.decodeIfPresent([Int].self, forKey: .span)
    spellConfidence = try container.decodeIfPresent(Double.self, forKey: .spellConfidence)
    unit = try container.decodeIfPresent(String.self, forKey: .unit)
    value = try container.decode(Double?.self, forKey: .value)
  }
}

public struct ExtractionListAnswer: Decodable, Sendable, Equatable {
  public let confidence: Double?
  public let confidences: [Double]?
  public let guess: [ExtractionScalar]?
  public let pNull: Double?
  public let source: String?
  public let spans: [[Int]?]?
  public let spellConfidence: Double?
  public let value: [ExtractionScalar]?

  private enum CodingKeys: String, CodingKey {
    case confidence
    case confidences
    case guess
    case pNull = "p_null"
    case source
    case spans
    case spellConfidence = "spell_confidence"
    case value
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    confidence = try container.decodeIfPresent(Double.self, forKey: .confidence)
    confidences = try container.decodeIfPresent([Double].self, forKey: .confidences)
    guess = try container.decodeIfPresent([ExtractionScalar].self, forKey: .guess)
    pNull = try container.decodeIfPresent(Double.self, forKey: .pNull)
    source = try container.decodeIfPresent(String.self, forKey: .source)
    spans = try container.decodeIfPresent([[Int]?].self, forKey: .spans)
    spellConfidence = try container.decodeIfPresent(Double.self, forKey: .spellConfidence)
    value = try container.decode([ExtractionScalar]?.self, forKey: .value)
  }
}

public struct ExtractionEstimateAnswer: Decodable, Sendable, Equatable {
  public let confidence: Double?
  public let guess: ExtractionScalar?
  public let mean: ExtractionScalar?
  public let median: ExtractionScalar?
  public let pAbove: Double?
  public let pBelow: Double?
  public let pNull: Double?
  public let p10: ExtractionScalar?
  public let p90: ExtractionScalar?
  public let quantiles: [ExtractionScalar]?
  public let source: String?
  public let spellConfidence: Double?
  public let value: ExtractionScalar?

  private enum CodingKeys: String, CodingKey {
    case confidence
    case guess
    case mean
    case median
    case pAbove = "p_above"
    case pBelow = "p_below"
    case pNull = "p_null"
    case p10
    case p90
    case quantiles
    case source
    case spellConfidence = "spell_confidence"
    case value
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    confidence = try container.decodeIfPresent(Double.self, forKey: .confidence)
    guess = try container.decodeIfPresent(ExtractionScalar.self, forKey: .guess)
    mean = try container.decodeIfPresent(ExtractionScalar.self, forKey: .mean)
    median = try container.decodeIfPresent(ExtractionScalar.self, forKey: .median)
    pAbove = try container.decodeIfPresent(Double.self, forKey: .pAbove)
    pBelow = try container.decodeIfPresent(Double.self, forKey: .pBelow)
    pNull = try container.decodeIfPresent(Double.self, forKey: .pNull)
    p10 = try container.decodeIfPresent(ExtractionScalar.self, forKey: .p10)
    p90 = try container.decodeIfPresent(ExtractionScalar.self, forKey: .p90)
    quantiles = try container.decodeIfPresent([ExtractionScalar].self, forKey: .quantiles)
    source = try container.decodeIfPresent(String.self, forKey: .source)
    spellConfidence = try container.decodeIfPresent(Double.self, forKey: .spellConfidence)
    value = try container.decode(ExtractionScalar?.self, forKey: .value)
  }
}

public struct ExtractionForecastAnswer: Decodable, Sendable, Equatable {
  public let confidence: Double?
  public let guess: [ExtractionScalar]?
  public let mean: [ExtractionScalar]?
  public let median: [ExtractionScalar]?
  public let pNull: Double?
  public let p10: [ExtractionScalar]?
  public let p90: [ExtractionScalar]?
  public let source: String?
  public let spellConfidence: Double?
  public let steps: [ExtractionForecastStep]?
  public let value: [ExtractionScalar]?

  private enum CodingKeys: String, CodingKey {
    case confidence
    case guess
    case mean
    case median
    case pNull = "p_null"
    case p10
    case p90
    case source
    case spellConfidence = "spell_confidence"
    case steps
    case value
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    confidence = try container.decodeIfPresent(Double.self, forKey: .confidence)
    guess = try container.decodeIfPresent([ExtractionScalar].self, forKey: .guess)
    mean = try container.decodeIfPresent([ExtractionScalar].self, forKey: .mean)
    median = try container.decodeIfPresent([ExtractionScalar].self, forKey: .median)
    pNull = try container.decodeIfPresent(Double.self, forKey: .pNull)
    p10 = try container.decodeIfPresent([ExtractionScalar].self, forKey: .p10)
    p90 = try container.decodeIfPresent([ExtractionScalar].self, forKey: .p90)
    source = try container.decodeIfPresent(String.self, forKey: .source)
    spellConfidence = try container.decodeIfPresent(Double.self, forKey: .spellConfidence)
    steps = try container.decodeIfPresent([ExtractionForecastStep].self, forKey: .steps)
    value = try container.decode([ExtractionScalar]?.self, forKey: .value)
  }
}

public struct ExtractionForecastStep: Decodable, Sendable, Equatable {
  public let mean: ExtractionScalar?
  public let median: ExtractionScalar?
  public let pAbove: Double?
  public let pBelow: Double?
  public let p10: ExtractionScalar?
  public let p90: ExtractionScalar?
  public let quantiles: [ExtractionScalar]?
  public let value: ExtractionScalar?

  private enum CodingKeys: String, CodingKey {
    case mean
    case median
    case pAbove = "p_above"
    case pBelow = "p_below"
    case p10
    case p90
    case quantiles
    case value
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    mean = try container.decodeIfPresent(ExtractionScalar.self, forKey: .mean)
    median = try container.decodeIfPresent(ExtractionScalar.self, forKey: .median)
    pAbove = try container.decodeIfPresent(Double.self, forKey: .pAbove)
    pBelow = try container.decodeIfPresent(Double.self, forKey: .pBelow)
    p10 = try container.decodeIfPresent(ExtractionScalar.self, forKey: .p10)
    p90 = try container.decodeIfPresent(ExtractionScalar.self, forKey: .p90)
    quantiles = try container.decodeIfPresent([ExtractionScalar].self, forKey: .quantiles)
    value = try container.decode(ExtractionScalar?.self, forKey: .value)
  }
}

public struct ExtractionsUsage: Decodable, Sendable, Equatable {
  public let cost: Double?
  public let imageTokens: Int?
  public let inputTokens: Int
  public let outputTokens: Int
  public let passes: Int?
  public let schemaTokens: Int?
  public let stateTokens: Int?

  private enum CodingKeys: String, CodingKey {
    case cost
    case imageTokens = "image_tokens"
    case inputTokens = "input_tokens"
    case outputTokens = "output_tokens"
    case passes
    case schemaTokens = "schema_tokens"
    case stateTokens = "state_tokens"
  }
}

public struct ExtractionsResponse: Decodable, Sendable, Equatable {
  public let id: String?
  public let model: String
  public let provider: String?
  public let answers: [String: ExtractionAnswer]
  public let usage: ExtractionsUsage
  public let stateText: String?
  public let truncated: Bool?

  private enum CodingKeys: String, CodingKey {
    case id
    case model
    case provider
    case answers
    case usage
    case stateText = "state_text"
    case truncated
  }
}
