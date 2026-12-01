public struct SubmitGenerationFeedbackRequest: Codable, Sendable, Equatable {
  public let generationID: String
  /// Feedback category, such as `incorrect_response`, `latency`, or `other`.
  public let category: String
  /// Optional comment. OpenRouter accepts at most 1,000 characters.
  public let comment: String?

  public init(generationID: String, category: String, comment: String? = nil) {
    self.generationID = generationID
    self.category = category
    self.comment = comment
  }

  enum CodingKeys: String, CodingKey {
    case generationID = "generation_id"
    case category
    case comment
  }
}

public struct SubmitGenerationFeedbackResponse: Codable, Sendable, Equatable {
  public let data: Confirmation

  public struct Confirmation: Codable, Sendable, Equatable {
    public let success: Bool

    private enum CodingKeys: String, CodingKey {
      case success
    }

    public init(from decoder: Decoder) throws {
      let container = try decoder.container(keyedBy: CodingKeys.self)
      success = try container.decode(Bool.self, forKey: .success)
      guard success else {
        throw DecodingError.dataCorruptedError(
          forKey: .success, in: container, debugDescription: "Expected feedback confirmation")
      }
    }
  }
}
