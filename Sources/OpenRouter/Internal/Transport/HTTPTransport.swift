import Foundation

#if canImport(FoundationNetworking)
  import FoundationNetworking
#endif

enum HTTPPath: CustomStringConvertible {
  case raw(String)
  case preEscaped(String)

  var description: String {
    switch self {
    case .raw(let value), .preEscaped(let value): value
    }
  }
}

struct HTTPTransport: @unchecked Sendable {
  let configuration: OpenRouterClient.Configuration
  let session: URLSession

  init(configuration: OpenRouterClient.Configuration, session: URLSession = .shared) {
    self.configuration = configuration
    self.session = session
  }

  func post<Request: Encodable, Response: Decodable>(
    path: String,
    requestBody: Request,
    responseType: Response.Type,
    requiresAPIKey: Bool = true,
    sortedKeys: Bool = false,
    options: RequestOptions? = nil
  ) async throws -> Response {
    let request = try buildRequest(
      path: path, body: requestBody, requiresAPIKey: requiresAPIKey, sortedKeys: sortedKeys,
      options: options)
    log(.init(message: "request", method: "POST", path: redactedPath(from: request)))
    let (data, response) = try await execute(request: request, options: options)
    return try decodeResponse(data: data, response: response, responseType: responseType)
  }

  func post<Request: Encodable, Response: Decodable>(
    path: HTTPPath,
    requestBody: Request,
    responseType: Response.Type,
    options: RequestOptions? = nil
  ) async throws -> Response {
    var request = try buildPatchRequest(path: path, body: requestBody, options: options)
    request.httpMethod = "POST"
    log(.init(message: "request", method: "POST", path: redactedPath(from: request)))
    let (data, response) = try await execute(request: request, options: options)
    return try decodeResponse(data: data, response: response, responseType: responseType)
  }

  func post<Response: Decodable>(
    path: HTTPPath,
    queryItems: [URLQueryItem] = [],
    responseType: Response.Type,
    options: RequestOptions? = nil
  ) async throws -> Response {
    let request = try buildBodylessRequest(
      method: "POST", path: path, queryItems: queryItems, options: options)
    log(.init(message: "request", method: "POST", path: redactedPath(from: request)))
    let (data, response) = try await execute(request: request, options: options)
    return try decodeResponse(data: data, response: response, responseType: responseType)
  }

  func postData<Request: Encodable>(
    path: String,
    requestBody: Request,
    accept: String,
    options: RequestOptions? = nil
  ) async throws -> Data {
    let request = try buildRequest(path: path, body: requestBody, accept: accept, options: options)
    log(.init(message: "request", method: "POST", path: redactedPath(from: request)))
    let (data, response) = try await execute(request: request, options: options)
    return try decodeDataResponse(data: data, response: response)
  }

  func put<Request: Encodable, Response: Decodable>(
    path: HTTPPath,
    requestBody: Request,
    responseType: Response.Type,
    options: RequestOptions? = nil
  ) async throws -> Response {
    var request = try buildPatchRequest(path: path, body: requestBody, options: options)
    request.httpMethod = "PUT"
    log(.init(message: "request", method: "PUT", path: redactedPath(from: request)))
    let (data, response) = try await execute(request: request, options: options)
    return try decodeResponse(data: data, response: response, responseType: responseType)
  }

  func patch<Request: Encodable, Response: Decodable>(
    path: HTTPPath,
    requestBody: Request,
    responseType: Response.Type,
    options: RequestOptions? = nil
  ) async throws -> Response {
    let request = try buildPatchRequest(path: path, body: requestBody, options: options)
    log(.init(message: "request", method: "PATCH", path: redactedPath(from: request)))
    let (data, response) = try await execute(request: request, options: options)
    return try decodeResponse(data: data, response: response, responseType: responseType)
  }

  func delete<Response: Decodable>(
    path: HTTPPath,
    queryItems: [URLQueryItem] = [],
    responseType: Response.Type,
    options: RequestOptions? = nil
  ) async throws -> Response {
    let request = try buildBodylessRequest(
      method: "DELETE", path: path, queryItems: queryItems, options: options)
    log(.init(message: "request", method: "DELETE", path: redactedPath(from: request)))
    let (data, response) = try await execute(request: request, options: options)
    return try decodeResponse(data: data, response: response, responseType: responseType)
  }

  func deleteNoContent(path: HTTPPath, options: RequestOptions? = nil) async throws {
    let request = try buildBodylessRequest(method: "DELETE", path: path, options: options)
    log(.init(message: "request", method: "DELETE", path: redactedPath(from: request)))
    let (data, response) = try await execute(request: request, options: options)
    guard let http = response as? HTTPURLResponse else {
      throw OpenRouterError.invalidResponse
    }
    if (200..<300).contains(http.statusCode) {
      log(.init(message: "response", statusCode: http.statusCode))
      guard http.statusCode == 204 else { throw OpenRouterError.invalidResponse }
      return
    }
    log(.init(message: "api_error", statusCode: http.statusCode))
    throw mapAPIError(statusCode: http.statusCode, data: data)
  }

  func postMultipart<Response: Decodable>(
    path: String,
    body: Data,
    boundary: String,
    queryItems: [URLQueryItem] = [],
    responseType: Response.Type,
    options: RequestOptions? = nil
  ) async throws -> Response {
    guard let apiKey = configuration.apiKey, !apiKey.isEmpty else {
      throw OpenRouterError.missingAPIKey
    }
    guard
      var components = URLComponents(
        url: options?.baseURL ?? configuration.baseURL, resolvingAgainstBaseURL: false)
    else {
      throw OpenRouterError.invalidURL(path)
    }
    let separator = components.percentEncodedPath.hasSuffix("/") ? "" : "/"
    components.percentEncodedPath += "\(separator)\(percentEncodedRawPath(path))"
    if !queryItems.isEmpty { components.queryItems = queryItems }
    guard let url = components.url else { throw OpenRouterError.invalidURL(path) }
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.timeoutInterval = options?.timeout ?? configuration.timeout
    request.setValue(
      "multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
    request.setValue("application/json", forHTTPHeaderField: "Accept")
    request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
    applyCommonHeaders(to: &request)
    applyExtraHeaders(options?.extraHeaders ?? [:], to: &request)
    request.httpBody = body

    log(.init(message: "request", method: "POST", path: redactedPath(from: request)))
    let (data, response) = try await execute(request: request, options: options)
    return try decodeResponse(data: data, response: response, responseType: responseType)
  }

  func get<Response: Decodable>(
    path: String,
    queryItems: [URLQueryItem] = [],
    responseType: Response.Type,
    requiresAPIKey: Bool = true,
    options: RequestOptions? = nil
  ) async throws -> Response {
    try await get(
      path: .raw(path), queryItems: queryItems, responseType: responseType,
      requiresAPIKey: requiresAPIKey, options: options)
  }

  func get<Response: Decodable>(
    path: HTTPPath,
    queryItems: [URLQueryItem] = [],
    responseType: Response.Type,
    requiresAPIKey: Bool = true,
    options: RequestOptions? = nil
  ) async throws -> Response {
    let request = try buildGetRequest(
      path: path, queryItems: queryItems, requiresAPIKey: requiresAPIKey, options: options)
    log(.init(message: "request", method: "GET", path: redactedPath(from: request)))
    let (data, response) = try await execute(request: request, options: options)
    return try decodeResponse(data: data, response: response, responseType: responseType)
  }

  func postPublicForm<Response: Decodable>(
    path: String,
    fields: [(String, String)],
    responseType: Response.Type,
    options: RequestOptions? = nil
  ) async throws -> Response {
    var request = try buildGetRequest(
      path: .raw(path), requiresAPIKey: false, options: options)
    request.httpMethod = "POST"
    request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
    let allowed = CharacterSet(
      charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789*-._")
    func encode(_ value: String) -> String {
      value.addingPercentEncoding(withAllowedCharacters: allowed)?
        .replacingOccurrences(of: "%20", with: "+") ?? ""
    }
    let body = fields.map { "\(encode($0.0))=\(encode($0.1))" }.joined(separator: "&")
    request.httpBody = Data(body.utf8)
    log(.init(message: "request", method: "POST", path: redactedPath(from: request)))
    let (data, response) = try await execute(request: request, options: options)
    return try decodeResponse(data: data, response: response, responseType: responseType)
  }

  func getData(
    path: String,
    queryItems: [URLQueryItem] = [],
    accept: String,
    options: RequestOptions? = nil
  ) async throws -> (data: Data, contentType: String?) {
    try await getData(
      path: .raw(path), queryItems: queryItems, accept: accept, options: options)
  }

  func getData(
    path: HTTPPath,
    queryItems: [URLQueryItem] = [],
    accept: String,
    options: RequestOptions? = nil
  ) async throws -> (data: Data, contentType: String?) {
    let request = try buildGetRequest(
      path: path, queryItems: queryItems, accept: accept, options: options)
    log(.init(message: "request", method: "GET", path: redactedPath(from: request)))
    let (data, response) = try await execute(request: request, options: options)
    let decoded = try decodeDataResponse(data: data, response: response)
    return (decoded, (response as? HTTPURLResponse)?.value(forHTTPHeaderField: "Content-Type"))
  }

  func buildRequest<Body: Encodable>(
    path: String,
    body: Body,
    accept: String = "application/json",
    requiresAPIKey: Bool = true,
    sortedKeys: Bool = false,
    options: RequestOptions? = nil
  ) throws -> URLRequest {
    try validateAuthentication(requiresAPIKey: requiresAPIKey)

    let url = (options?.baseURL ?? configuration.baseURL).appendingPathComponent(path)

    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.timeoutInterval = options?.timeout ?? configuration.timeout
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.setValue(accept, forHTTPHeaderField: "Accept")
    if requiresAPIKey, let apiKey = configuration.apiKey {
      request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
    }

    applyCommonHeaders(to: &request)
    applyExtraHeaders(options?.extraHeaders ?? [:], to: &request)
    if !requiresAPIKey {
      request.setValue(nil, forHTTPHeaderField: "Authorization")
    }

    if let body = body as? ResponseCacheConfigProviding,
      let responseCache = body.responseCacheConfig
    {
      applyResponseCacheHeaders(responseCache, to: &request)
    }

    let encoder = JSONEncoder()
    if sortedKeys { encoder.outputFormatting.insert(.sortedKeys) }
    request.httpBody = try encoder.encode(body)
    return request
  }

  func buildGetRequest(
    path: HTTPPath,
    queryItems: [URLQueryItem] = [],
    accept: String = "application/json",
    requiresAPIKey: Bool = true,
    options: RequestOptions? = nil
  ) throws -> URLRequest {
    try validateAuthentication(requiresAPIKey: requiresAPIKey)

    guard
      var components = URLComponents(
        url: options?.baseURL ?? configuration.baseURL, resolvingAgainstBaseURL: false)
    else {
      throw OpenRouterError.invalidURL(path.description)
    }
    let separator = components.percentEncodedPath.hasSuffix("/") ? "" : "/"
    let encodedPath: String
    switch path {
    case .raw(let value): encodedPath = percentEncodedRawPath(value)
    case .preEscaped(let value): encodedPath = value
    }
    components.percentEncodedPath += "\(separator)\(encodedPath)"
    if !queryItems.isEmpty {
      components.queryItems = queryItems
      // Form-style query parsers treat bare plus signs as spaces.
      components.percentEncodedQuery = components.percentEncodedQuery?
        .replacingOccurrences(of: "+", with: "%2B")
    }
    guard let url = components.url else {
      throw OpenRouterError.invalidURL(path.description)
    }

    var request = URLRequest(url: url)
    request.httpMethod = "GET"
    request.timeoutInterval = options?.timeout ?? configuration.timeout
    request.setValue(accept, forHTTPHeaderField: "Accept")
    if requiresAPIKey, let apiKey = configuration.apiKey {
      request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
    }

    applyCommonHeaders(to: &request)
    applyExtraHeaders(options?.extraHeaders ?? [:], to: &request)

    if !requiresAPIKey {
      request.setValue(nil, forHTTPHeaderField: "Authorization")
    }
    return request
  }

  private func validateAuthentication(requiresAPIKey: Bool) throws {
    if !requiresAPIKey,
      session.configuration.httpAdditionalHeaders?.keys.contains(where: {
        ($0 as? String)?.caseInsensitiveCompare("Authorization") == .orderedSame
      }) == true
    {
      throw OpenRouterError.unauthenticatedSessionRequired
    }
    if requiresAPIKey && (configuration.apiKey?.isEmpty ?? true) {
      throw OpenRouterError.missingAPIKey
    }
  }

  func buildPatchRequest<Body: Encodable>(
    path: HTTPPath,
    body: Body,
    options: RequestOptions? = nil
  ) throws -> URLRequest {
    guard let apiKey = configuration.apiKey, !apiKey.isEmpty else {
      throw OpenRouterError.missingAPIKey
    }

    guard
      var components = URLComponents(
        url: options?.baseURL ?? configuration.baseURL, resolvingAgainstBaseURL: false
      )
    else {
      throw OpenRouterError.invalidURL(path.description)
    }
    let separator = components.percentEncodedPath.hasSuffix("/") ? "" : "/"
    let encodedPath: String
    switch path {
    case .raw(let value): encodedPath = percentEncodedRawPath(value)
    case .preEscaped(let value): encodedPath = value
    }
    components.percentEncodedPath += "\(separator)\(encodedPath)"
    guard let url = components.url else {
      throw OpenRouterError.invalidURL(path.description)
    }

    var request = URLRequest(url: url)
    request.httpMethod = "PATCH"
    request.timeoutInterval = options?.timeout ?? configuration.timeout
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.setValue("application/json", forHTTPHeaderField: "Accept")
    request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
    applyCommonHeaders(to: &request)
    applyExtraHeaders(options?.extraHeaders ?? [:], to: &request)
    request.httpBody = try JSONEncoder().encode(body)
    return request
  }

  private func buildBodylessRequest(
    method: String,
    path: HTTPPath,
    queryItems: [URLQueryItem] = [],
    options: RequestOptions? = nil
  ) throws -> URLRequest {
    guard let apiKey = configuration.apiKey, !apiKey.isEmpty else {
      throw OpenRouterError.missingAPIKey
    }

    guard
      var components = URLComponents(
        url: options?.baseURL ?? configuration.baseURL, resolvingAgainstBaseURL: false
      )
    else {
      throw OpenRouterError.invalidURL(path.description)
    }
    let separator = components.percentEncodedPath.hasSuffix("/") ? "" : "/"
    let encodedPath: String
    switch path {
    case .raw(let value): encodedPath = percentEncodedRawPath(value)
    case .preEscaped(let value): encodedPath = value
    }
    components.percentEncodedPath += "\(separator)\(encodedPath)"
    if !queryItems.isEmpty {
      components.queryItems = queryItems
    }
    guard let url = components.url else {
      throw OpenRouterError.invalidURL(path.description)
    }

    var request = URLRequest(url: url)
    request.httpMethod = method
    request.timeoutInterval = options?.timeout ?? configuration.timeout
    request.setValue("application/json", forHTTPHeaderField: "Accept")
    request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
    applyCommonHeaders(to: &request)
    applyExtraHeaders(options?.extraHeaders ?? [:], to: &request)
    return request
  }

  func mapAPIError(statusCode: Int, data: Data) -> OpenRouterError {
    let apiError = try? JSONDecoder().decode(OpenRouterAPIErrorEnvelope.self, from: data)
    return OpenRouterError.apiError(
      statusCode: statusCode,
      code: apiError?.error.code,
      message: apiError?.error.message,
      rawBody: String(data: data, encoding: .utf8)
    )
  }

  func decodeResponse<Response: Decodable>(
    data: Data,
    response: URLResponse,
    responseType: Response.Type
  ) throws -> Response {
    guard let http = response as? HTTPURLResponse else {
      throw OpenRouterError.invalidResponse
    }

    if (200..<300).contains(http.statusCode) {
      log(.init(message: "response", statusCode: http.statusCode))
      do {
        var decoded = try JSONDecoder().decode(responseType, from: data)
        if var attachable = decoded as? ResponseCacheMetadataAttachable {
          attachable.attachResponseCacheMetadata(parseResponseCacheMetadata(from: http))
          if let value = attachable as? Response {
            decoded = value
          }
        }
        return decoded
      } catch {
        throw OpenRouterError.decodingFailed(statusCode: http.statusCode, underlying: error)
      }
    }

    log(.init(message: "api_error", statusCode: http.statusCode))
    throw mapAPIError(statusCode: http.statusCode, data: data)
  }

  private func decodeDataResponse(data: Data, response: URLResponse) throws -> Data {
    guard let http = response as? HTTPURLResponse else {
      throw OpenRouterError.invalidResponse
    }

    if (200..<300).contains(http.statusCode) {
      log(.init(message: "response", statusCode: http.statusCode))
      return data
    }

    log(.init(message: "api_error", statusCode: http.statusCode))
    throw mapAPIError(statusCode: http.statusCode, data: data)
  }

  private func log(_ event: OpenRouterDebugEvent) {
    configuration.debugLogger?(event)
  }

  private func redactedPath(from request: URLRequest) -> String? {
    guard let url = request.url else { return nil }
    return url.path
  }

  private func applyResponseCacheHeaders(
    _ config: ResponseCacheConfig, to request: inout URLRequest
  ) {
    if let enabled = config.enabled {
      request.setValue(enabled ? "true" : "false", forHTTPHeaderField: "X-OpenRouter-Cache")
    }
    if let ttlSeconds = config.ttlSeconds {
      request.setValue(String(ttlSeconds), forHTTPHeaderField: "X-OpenRouter-Cache-TTL")
    }
    if let clear = config.clear {
      request.setValue(clear ? "true" : "false", forHTTPHeaderField: "X-OpenRouter-Cache-Clear")
    }
  }

  private func applyCommonHeaders(to request: inout URLRequest) {
    if let referer = configuration.httpReferer {
      request.setValue(referer, forHTTPHeaderField: "HTTP-Referer")
    }

    if let appTitle = configuration.appTitle {
      request.setValue(appTitle, forHTTPHeaderField: "X-OpenRouter-Title")
    } else if let title = configuration.xTitle {
      request.setValue(title, forHTTPHeaderField: "X-OpenRouter-Title")
    }

    if let categories = configuration.appCategories, !categories.isEmpty {
      request.setValue(
        categories.joined(separator: ","), forHTTPHeaderField: "X-OpenRouter-Categories")
    }

    if let experimentalMetadata = configuration.experimentalMetadata {
      request.setValue(
        experimentalMetadata,
        forHTTPHeaderField: "X-OpenRouter-Experimental-Metadata"
      )
    }
  }

  private func applyExtraHeaders(_ headers: [String: String], to request: inout URLRequest) {
    for (key, value) in headers {
      request.setValue(value, forHTTPHeaderField: key)
    }
  }

  private func percentEncodedRawPath(_ path: String) -> String {
    let allowed = CharacterSet(
      charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~/")
    return path.addingPercentEncoding(withAllowedCharacters: allowed) ?? path
  }

  private func execute(request: URLRequest, options: RequestOptions?) async throws -> (
    Data, URLResponse
  ) {
    let policy = options?.retries ?? .none
    switch policy {
    case .none:
      return try await session.data(for: request)
    case .backoff(
      let maxAttempts,
      let initialDelay,
      let maxDelay,
      let exponent,
      let retryStatusCodes,
      let retryConnectionErrors
    ):
      var attempt = 1
      var lastError: Error?

      while attempt <= maxAttempts {
        do {
          let result = try await session.data(for: request)
          if shouldRetry(response: result.1, retryStatusCodes: retryStatusCodes),
            attempt < maxAttempts
          {
            log(
              .init(
                message: "retry_status",
                method: request.httpMethod,
                path: redactedPath(from: request),
                statusCode: (result.1 as? HTTPURLResponse)?.statusCode,
                retryAttempt: attempt
              ))
            let delay = nextDelay(
              response: result.1,
              attempt: attempt,
              initialDelay: initialDelay,
              maxDelay: maxDelay,
              exponent: exponent
            )
            try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            attempt += 1
            continue
          }
          return result
        } catch {
          lastError = error
          let canRetryConnectionError =
            retryConnectionErrors && error is URLError && attempt < maxAttempts
          guard canRetryConnectionError else { throw error }
          log(
            .init(
              message: "retry_connection_error",
              method: request.httpMethod,
              path: redactedPath(from: request),
              retryAttempt: attempt
            ))
          let delay = min(maxDelay, initialDelay * pow(exponent, Double(attempt - 1)))
          try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
          attempt += 1
        }
      }

      throw lastError ?? URLError(.unknown)
    }
  }

  private func shouldRetry(response: URLResponse, retryStatusCodes: Set<Int>) -> Bool {
    guard let http = response as? HTTPURLResponse else { return false }
    if retryStatusCodes.contains(http.statusCode) { return true }
    if retryStatusCodes.contains(500) && (500...599).contains(http.statusCode) { return true }
    return false
  }

  private func nextDelay(
    response: URLResponse,
    attempt: Int,
    initialDelay: TimeInterval,
    maxDelay: TimeInterval,
    exponent: Double
  ) -> TimeInterval {
    if let http = response as? HTTPURLResponse,
      let retryAfter = http.value(forHTTPHeaderField: "Retry-After"),
      let retryAfterSeconds = TimeInterval(retryAfter)
    {
      return min(maxDelay, retryAfterSeconds)
    }
    return min(maxDelay, initialDelay * pow(exponent, Double(attempt - 1)))
  }

  func parseResponseCacheMetadata(from response: HTTPURLResponse) -> ResponseCacheMetadata? {
    let status = response.value(forHTTPHeaderField: "X-OpenRouter-Cache-Status")
    let age = response.value(forHTTPHeaderField: "X-OpenRouter-Cache-Age").flatMap(Int.init)
    let ttl = response.value(forHTTPHeaderField: "X-OpenRouter-Cache-TTL").flatMap(Int.init)
    let generationID = response.value(forHTTPHeaderField: "X-Generation-Id")

    if status == nil, age == nil, ttl == nil, generationID == nil {
      return nil
    }

    return ResponseCacheMetadata(
      status: status,
      ageSeconds: age,
      ttlSeconds: ttl,
      generationID: generationID
    )
  }
}

protocol ResponseCacheConfigProviding {
  var responseCacheConfig: ResponseCacheConfig? { get }
}

protocol ResponseCacheMetadataAttachable {
  mutating func attachResponseCacheMetadata(_ metadata: ResponseCacheMetadata?)
}

struct OpenRouterAPIErrorEnvelope: Codable, Equatable, Sendable {
  let error: OpenRouterAPIErrorBody
}

struct OpenRouterAPIErrorBody: Codable, Equatable, Sendable {
  let code: Int?
  let message: String?
}

extension ChatCompletionRequest: ResponseCacheConfigProviding {
  var responseCacheConfig: ResponseCacheConfig? { responseCache }
}

extension EmbeddingRequest: ResponseCacheConfigProviding {
  var responseCacheConfig: ResponseCacheConfig? { responseCache }
}

extension CompletionRequest: ResponseCacheConfigProviding {
  var responseCacheConfig: ResponseCacheConfig? { responseCache }
}

extension ChatCompletionResponse: ResponseCacheMetadataAttachable {
  mutating func attachResponseCacheMetadata(_ metadata: ResponseCacheMetadata?) {
    responseCache = metadata
  }
}

extension EmbeddingResponse: ResponseCacheMetadataAttachable {
  mutating func attachResponseCacheMetadata(_ metadata: ResponseCacheMetadata?) {
    responseCache = metadata
  }
}

extension CompletionResponse: ResponseCacheMetadataAttachable {
  mutating func attachResponseCacheMetadata(_ metadata: ResponseCacheMetadata?) {
    responseCache = metadata
  }
}
