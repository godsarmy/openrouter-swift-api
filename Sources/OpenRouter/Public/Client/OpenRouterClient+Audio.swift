import Foundation

#if canImport(FoundationNetworking)
  import FoundationNetworking
#endif

extension OpenRouterClient {
  public func createAudioSpeech(
    _ request: AudioSpeechRequest,
    options: RequestOptions? = nil
  ) async throws -> Data {
    try await transport.postData(
      path: "audio/speech",
      requestBody: request,
      accept: "audio/mpeg, audio/pcm",
      options: options
    )
  }

  public func createAudioTranscriptions(
    _ request: AudioTranscriptionRequest,
    options: RequestOptions? = nil
  ) async throws -> AudioTranscriptionResponse {
    let boundary = "OpenRouterBoundary-\(UUID().uuidString)"
    return try await transport.postMultipart(
      path: "audio/transcriptions",
      body: makeAudioTranscriptionMultipartBody(request, boundary: boundary),
      boundary: boundary,
      responseType: AudioTranscriptionResponse.self,
      options: options
    )
  }

  public func listSpeechModels(options: RequestOptions? = nil) async throws
    -> AudioDiscoveryResponse
  {
    try await transport.get(
      path: "audio/speech/models", responseType: AudioDiscoveryResponse.self,
      requiresAPIKey: false, options: options)
  }

  public func getSpeechModel(
    author: String, slug: String, options: RequestOptions? = nil
  ) async throws -> AudioDiscoveryModel {
    try await transport.get(
      path: .preEscaped(
        "audio/speech/models/\(escapePathSegment(author))/\(escapePathSegment(slug))"),
      responseType: AudioDiscoveryModel.self, requiresAPIKey: false, options: options)
  }

  public func listTranscriptionModels(options: RequestOptions? = nil) async throws
    -> AudioDiscoveryResponse
  {
    try await transport.get(
      path: "audio/transcriptions/models", responseType: AudioDiscoveryResponse.self,
      requiresAPIKey: false, options: options)
  }

  public func getTranscriptionModel(
    author: String, slug: String, options: RequestOptions? = nil
  ) async throws -> AudioDiscoveryModel {
    try await transport.get(
      path: .preEscaped(
        "audio/transcriptions/models/\(escapePathSegment(author))/\(escapePathSegment(slug))"),
      responseType: AudioDiscoveryModel.self, requiresAPIKey: false, options: options)
  }

  /// Submits an asynchronous speech job. Completed output is delivered by signed URL.
  public func createAudioSpeechJob(
    _ request: AudioSpeechRequest, options: RequestOptions? = nil
  ) async throws -> SpeechGenerationJobResponse {
    try await transport.post(
      path: "audio/speech/jobs", requestBody: request,
      responseType: SpeechGenerationJobResponse.self, options: options)
  }

  public func getAudioSpeechJob(
    id: String, options: RequestOptions? = nil
  ) async throws -> SpeechGenerationJobResponse {
    try await transport.get(
      path: .preEscaped("audio/speech/jobs/\(escapePathSegment(id))"),
      responseType: SpeechGenerationJobResponse.self, options: options)
  }

  public var audio: AudioResource { AudioResource(client: self) }

  public struct AudioResource: Sendable {
    fileprivate let client: OpenRouterClient

    public func listSpeechModels(options: RequestOptions? = nil) async throws
      -> AudioDiscoveryResponse
    {
      try await client.listSpeechModels(options: options)
    }

    public func getSpeechModel(
      author: String, slug: String, options: RequestOptions? = nil
    ) async throws -> AudioDiscoveryModel {
      try await client.getSpeechModel(author: author, slug: slug, options: options)
    }

    public func listTranscriptionModels(options: RequestOptions? = nil) async throws
      -> AudioDiscoveryResponse
    {
      try await client.listTranscriptionModels(options: options)
    }

    public func getTranscriptionModel(
      author: String, slug: String, options: RequestOptions? = nil
    ) async throws -> AudioDiscoveryModel {
      try await client.getTranscriptionModel(author: author, slug: slug, options: options)
    }

    public func createSpeechJob(
      _ request: AudioSpeechRequest, options: RequestOptions? = nil
    ) async throws -> SpeechGenerationJobResponse {
      try await client.createAudioSpeechJob(request, options: options)
    }

    public func getSpeechJob(
      id: String, options: RequestOptions? = nil
    ) async throws -> SpeechGenerationJobResponse {
      try await client.getAudioSpeechJob(id: id, options: options)
    }

    public func speech(
      _ request: AudioSpeechRequest,
      options: RequestOptions? = nil
    ) async throws -> Data {
      try await client.createAudioSpeech(request, options: options)
    }

    public func transcribe(
      _ request: AudioTranscriptionRequest,
      options: RequestOptions? = nil
    ) async throws -> AudioTranscriptionResponse {
      try await client.createAudioTranscriptions(request, options: options)
    }
  }
}
