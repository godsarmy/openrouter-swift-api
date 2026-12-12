/// Status and results for an asynchronous image generation.
public struct ImageGenerationJobResponse: Decodable, Sendable, Equatable {
  public let id: String
  public let pollingURL: String
  /// Known states are pending, in_progress, completed, and failed.
  public let status: String
  public let generationID: String?
  public let urls: [String]?
  /// Unix timestamp in seconds for the signed URLs.
  public let expiresAt: Int?
  public let error: String?
  public let usage: ImageGenerationUsage?

  private enum CodingKeys: String, CodingKey {
    case id, status, urls, error, usage
    case pollingURL = "polling_url"
    case generationID = "generation_id"
    case expiresAt = "expires_at"
  }
}

/// Status and results for an asynchronous speech generation.
public struct SpeechGenerationJobResponse: Decodable, Sendable, Equatable {
  public let id: String
  public let generationID: String
  public let pollingURL: String
  /// Known states are pending, in_progress, completed, and failed.
  public let status: String
  /// Signed audio URL when completed and the caller has content access.
  public let url: String?
  public let mediaType: String?
  /// Unix timestamp in seconds for the signed URL.
  public let expiresAt: Int?
  public let error: String?
  public let usage: SpeechGenerationUsage?

  private enum CodingKeys: String, CodingKey {
    case id, status, url, error, usage
    case generationID = "generation_id"
    case pollingURL = "polling_url"
    case mediaType = "media_type"
    case expiresAt = "expires_at"
  }
}

public struct SpeechGenerationUsage: Decodable, Sendable, Equatable {
  public let cost: Double?
  public let inputCharacters: Int?
  public let isBYOK: Bool?

  private enum CodingKeys: String, CodingKey {
    case cost
    case inputCharacters = "input_characters"
    case isBYOK = "is_byok"
  }
}
