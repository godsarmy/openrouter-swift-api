public struct SessionCostResponse: Codable, Sendable, Equatable {
  public let data: [SessionCostItem]
  public let meta: SessionCostMeta
}

/// Aggregate cost for a published harness, model, and session turn range.
public struct SessionCostItem: Codable, Sendable, Equatable {
  public let appSlug: String
  public let appName: String
  public let modelPermaslug: String
  public let turnRange: String
  public let medianSessionCostUSD: Double

  enum CodingKeys: String, CodingKey {
    case appSlug = "app_slug"
    case appName = "app_name"
    case modelPermaslug = "model_permaslug"
    case turnRange = "turn_range"
    case medianSessionCostUSD = "median_session_cost_usd"
  }
}

public struct SessionCostMeta: Codable, Sendable, Equatable {
  public let asOf: String
  public let version: String
  /// Number of sampled days, or nil when no snapshot is published.
  public let windowDays: Int?
  /// UTC date of the last sampled day, or nil when no snapshot is published.
  public let windowEndDate: String?

  private enum CodingKeys: String, CodingKey {
    case asOf = "as_of"
    case version
    case windowDays = "window_days"
    case windowEndDate = "window_end_date"
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    asOf = try container.decode(String.self, forKey: .asOf)
    version = try container.decode(String.self, forKey: .version)
    windowDays = try container.decode(Int?.self, forKey: .windowDays)
    windowEndDate = try container.decode(String?.self, forKey: .windowEndDate)
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(asOf, forKey: .asOf)
    try container.encode(version, forKey: .version)
    try container.encode(windowDays, forKey: .windowDays)
    try container.encode(windowEndDate, forKey: .windowEndDate)
  }
}
