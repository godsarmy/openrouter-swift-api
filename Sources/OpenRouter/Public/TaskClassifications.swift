public enum TaskClassificationWindow: String, Codable, Sendable {
  case sevenDays = "7d"
}

public struct TaskClassificationResponse: Codable, Sendable, Equatable {
  public let data: TaskClassificationData
}

public struct TaskClassificationData: Codable, Sendable, Equatable {
  /// The expected upper bound of the window as a UTC date (YYYY-MM-DD).
  public let asOf: String
  public let windowDays: Int
  public let classifications: [TaskClassificationItem]
  public let macroCategories: [TaskClassificationMacroCategory]

  enum CodingKeys: String, CodingKey {
    case asOf = "as_of"
    case windowDays = "window_days"
    case classifications
    case macroCategories = "macro_categories"
  }
}

public struct TaskClassificationItem: Codable, Sendable, Equatable {
  public let tag: String
  public let displayName: String
  public let macroCategory: String
  /// Share of all classified sampled requests.
  public let usageShare: Double
  /// Share of all classified sampled tokens.
  public let tokenShare: Double
  /// Share of sampled requests within the macro-category.
  public let categoryUsageShare: Double
  /// Share of sampled tokens within the macro-category.
  public let categoryTokenShare: Double
  /// Top models within this classification, ordered by request volume.
  public let models: [TaskClassificationModel]

  enum CodingKeys: String, CodingKey {
    case tag
    case displayName = "display_name"
    case macroCategory = "macro_category"
    case usageShare = "usage_share"
    case tokenShare = "token_share"
    case categoryUsageShare = "category_usage_share"
    case categoryTokenShare = "category_token_share"
    case models
  }
}

public struct TaskClassificationModel: Codable, Sendable, Equatable {
  /// The model's stable identifier (permaslug).
  public let id: String
  public let tagUsageShare: Double
  public let tagTokenShare: Double

  enum CodingKeys: String, CodingKey {
    case id
    case tagUsageShare = "tag_usage_share"
    case tagTokenShare = "tag_token_share"
  }
}

public struct TaskClassificationMacroCategory: Codable, Sendable, Equatable {
  public let key: String
  public let label: String
  public let usageShare: Double
  public let tokenShare: Double

  enum CodingKeys: String, CodingKey {
    case key
    case label
    case usageShare = "usage_share"
    case tokenShare = "token_share"
  }
}
