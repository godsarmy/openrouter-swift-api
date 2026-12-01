import Foundation
import XCTest

@testable import OpenRouter

#if canImport(FoundationNetworking)
  import FoundationNetworking
#endif

final class OpenRouterGenerationsTests: XCTestCase {
  override class func setUp() {
    super.setUp()
    URLProtocolGenerationsStub.register()
  }

  override class func tearDown() {
    URLProtocolGenerationsStub.unregister()
    super.tearDown()
  }

  func testGetGenerationBuildsGETWithIdQueryAndHeaders() async throws {
    URLProtocolGenerationsStub.handler = { request in
      XCTAssertEqual(request.httpMethod, "GET")
      XCTAssertEqual(request.url?.path, "/api/v1/generation")
      XCTAssertEqual(
        URLComponents(url: request.url!, resolvingAgainstBaseURL: false)?.queryItems?.first?.name,
        "id")
      XCTAssertEqual(
        URLComponents(url: request.url!, resolvingAgainstBaseURL: false)?.queryItems?.first?.value,
        "gen_1")
      XCTAssertEqual(request.value(forHTTPHeaderField: "Authorization"), "Bearer test-key")
      XCTAssertEqual(request.value(forHTTPHeaderField: "HTTP-Referer"), "https://example.com")
      XCTAssertEqual(request.value(forHTTPHeaderField: "X-OpenRouter-Title"), "Test App")
      let body = #"{"data":{"id":"gen_1","status":"ok"}}"#.data(using: .utf8)!
      let response = HTTPURLResponse(
        url: request.url!, statusCode: 200, httpVersion: nil,
        headerFields: ["Content-Type": "application/json"])!
      return (response, body)
    }

    let value = try await makeClient().getGeneration(id: "gen_1")
    XCTAssertEqual(value.data?.id, "gen_1")
  }

  func testListGenerationContentBuildsGETWithIdQueryAndHeaders() async throws {
    URLProtocolGenerationsStub.handler = { request in
      XCTAssertEqual(request.httpMethod, "GET")
      XCTAssertEqual(request.url?.path, "/api/v1/generation/content")
      XCTAssertEqual(
        URLComponents(url: request.url!, resolvingAgainstBaseURL: false)?.queryItems?.first?.name,
        "id")
      XCTAssertEqual(
        URLComponents(url: request.url!, resolvingAgainstBaseURL: false)?.queryItems?.first?.value,
        "gen_2")
      XCTAssertEqual(request.value(forHTTPHeaderField: "Authorization"), "Bearer test-key")
      XCTAssertEqual(request.value(forHTTPHeaderField: "HTTP-Referer"), "https://example.com")
      XCTAssertEqual(request.value(forHTTPHeaderField: "X-OpenRouter-Title"), "Test App")
      let body =
        #"{"data":{"id":"gen_2","raw_content":{"items":[{"type":"text","text":"hello"}]}}}"#.data(
          using: .utf8)!
      let response = HTTPURLResponse(
        url: request.url!, statusCode: 200, httpVersion: nil,
        headerFields: ["Content-Type": "application/json"])!
      return (response, body)
    }

    let value = try await makeClient().listGenerationContent(id: "gen_2")
    XCTAssertEqual(value.data?.id, "gen_2")
  }

  func testGenerationMethodsDecodeTypedObject() async throws {
    URLProtocolGenerationsStub.handler = { request in
      let body = #"{"data":{"id":"gen_typed","provider_name":"openai","tokens_prompt":7}}"#.data(
        using: .utf8)!
      let response = HTTPURLResponse(
        url: request.url!, statusCode: 200, httpVersion: nil,
        headerFields: ["Content-Type": "application/json"])!
      return (response, body)
    }

    let value = try await makeClient().getGeneration(id: "any")
    XCTAssertEqual(value.data?.id, "gen_typed")
    XCTAssertEqual(value.data?.providerName, "openai")
    XCTAssertEqual(value.data?.tokensPrompt, 7)
  }

  func testListGenerationContentResponseDecodesTypedObject() async throws {
    URLProtocolGenerationsStub.handler = { request in
      let body =
        #"{"data":{"id":"gen_typed_content","raw_content":{"items":[{"type":"text","text":"hello"}]}}}"#
        .data(using: .utf8)!
      let response = HTTPURLResponse(
        url: request.url!, statusCode: 200, httpVersion: nil,
        headerFields: ["Content-Type": "application/json"])!
      return (response, body)
    }

    let value = try await makeClient().listGenerationContent(id: "any")
    XCTAssertEqual(value.data?.id, "gen_typed_content")
    XCTAssertNotNil(value.data?.rawContent)
  }

  func testGenerationRawMethodsDecodeJSONValueObject() async throws {
    URLProtocolGenerationsStub.handler = { request in
      let body = #"{"nested":{"count":2},"ok":true}"#.data(using: .utf8)!
      let response = HTTPURLResponse(
        url: request.url!, statusCode: 200, httpVersion: nil,
        headerFields: ["Content-Type": "application/json"])!
      return (response, body)
    }

    let value = try await makeClient().getGenerationRaw(id: "any")
    guard case .object(let obj) = value else { return XCTFail("Expected object") }
    XCTAssertEqual(obj["ok"], .bool(true))
  }

  func testListGenerationContentRawMethodDecodeJSONValueObject() async throws {
    URLProtocolGenerationsStub.handler = { request in
      XCTAssertEqual(request.url?.path, "/api/v1/generation/content")
      let body = #"{"items":[{"type":"text","text":"hello"}],"ok":true}"#.data(using: .utf8)!
      let response = HTTPURLResponse(
        url: request.url!, statusCode: 200, httpVersion: nil,
        headerFields: ["Content-Type": "application/json"])!
      return (response, body)
    }

    let value = try await makeClient().listGenerationContentRaw(id: "any")
    guard case .object(let obj) = value else { return XCTFail("Expected object") }
    XCTAssertEqual(obj["ok"], .bool(true))
  }

  func testGenerationMethodsMapAPIErrorEnvelope() async throws {
    URLProtocolGenerationsStub.handler = { request in
      let body = #"{"error":{"code":404,"message":"missing generation"}}"#.data(using: .utf8)!
      let response = HTTPURLResponse(
        url: request.url!, statusCode: 404, httpVersion: nil,
        headerFields: ["Content-Type": "application/json"])!
      return (response, body)
    }

    do {
      _ = try await makeClient().getGenerationRaw(id: "missing")
      XCTFail("Expected apiError")
    } catch let error as OpenRouterError {
      guard case .apiError(let status, let code, let message, _) = error else {
        return XCTFail("Unexpected error: \(error)")
      }
      XCTAssertEqual(status, 404)
      XCTAssertEqual(code, 404)
      XCTAssertEqual(message, "missing generation")
    }
  }

  func testGenerationMethodsMapNonJSONErrorBodyToAPIErrorWithRawBody() async throws {
    URLProtocolGenerationsStub.handler = { request in
      let body = "gateway timeout".data(using: .utf8)!
      let response = HTTPURLResponse(
        url: request.url!, statusCode: 504, httpVersion: nil,
        headerFields: ["Content-Type": "text/plain"])!
      return (response, body)
    }

    do {
      _ = try await makeClient().getGenerationRaw(id: "gen_timeout")
      XCTFail("Expected apiError")
    } catch let error as OpenRouterError {
      guard case .apiError(let status, let code, let message, let rawBody) = error else {
        return XCTFail("Unexpected error: \(error)")
      }
      XCTAssertEqual(status, 504)
      XCTAssertNil(code)
      XCTAssertNil(message)
      XCTAssertEqual(rawBody, "gateway timeout")
    }
  }

  func testGenerationMethodsMap200InvalidJSONToDecodingFailed() async throws {
    URLProtocolGenerationsStub.handler = { request in
      let body = "{not-json}".data(using: .utf8)!
      let response = HTTPURLResponse(
        url: request.url!, statusCode: 200, httpVersion: nil,
        headerFields: ["Content-Type": "application/json"])!
      return (response, body)
    }

    do {
      _ = try await makeClient().getGenerationRaw(id: "gen_bad_json")
      XCTFail("Expected decodingFailed")
    } catch let error as OpenRouterError {
      guard case .decodingFailed(let statusCode, let underlying) = error else {
        return XCTFail("Unexpected error: \(error)")
      }
      XCTAssertEqual(statusCode, 200)
      XCTAssertFalse(underlying.isEmpty)
    }
  }

  func testGenerationMethodsBubbleTransportFailure() async throws {
    URLProtocolGenerationsStub.handler = { _ in
      throw URLError(.notConnectedToInternet)
    }

    do {
      _ = try await makeClient().getGenerationRaw(id: "gen_network")
      XCTFail("Expected URLError")
    } catch let error as URLError {
      XCTAssertEqual(error.code, .notConnectedToInternet)
    }
  }

  func testSubmitFeedbackWireShapeAndAlias() async throws {
    for comment in [nil, "Sample feedback"] as [String?] {
      let feedback = SubmitGenerationFeedbackRequest(
        generationID: "gen-example", category: "incorrect_response", comment: comment)
      URLProtocolGenerationsStub.handler = { request in
        XCTAssertEqual(request.httpMethod, "POST")
        XCTAssertEqual(request.url?.path, "/api/v1/generation/feedback")
        XCTAssertNil(request.url?.query)
        XCTAssertEqual(request.value(forHTTPHeaderField: "Authorization"), "Bearer test-key")
        XCTAssertEqual(request.value(forHTTPHeaderField: "Content-Type"), "application/json")
        let body = try XCTUnwrap(requestBodyData(request))
        let json = try JSONDecoder().decode([String: String].self, from: body)
        var expected = ["generation_id": "gen-example", "category": "incorrect_response"]
        expected["comment"] = comment
        XCTAssertEqual(json, expected)
        let response = try XCTUnwrap(
          HTTPURLResponse(
            url: XCTUnwrap(request.url), statusCode: 200, httpVersion: nil, headerFields: nil))
        return (response, Data(#"{"data":{"success":true}}"#.utf8))
      }

      let result: SubmitGenerationFeedbackResponse
      if comment == nil {
        result = try await makeClient().submitGenerationFeedback(feedback)
      } else {
        result = try await makeClient().generations.submitFeedback(feedback)
      }
      XCTAssertTrue(result.data.success)
    }
  }

  func testSubmitFeedbackPreservesAPIErrors() async throws {
    let feedback = SubmitGenerationFeedbackRequest(generationID: "gen-example", category: "other")
    for status in [400, 401, 403, 404, 409, 429, 500, 503] {
      URLProtocolGenerationsStub.handler = { request in
        let response = try XCTUnwrap(
          HTTPURLResponse(
            url: XCTUnwrap(request.url), statusCode: status, httpVersion: nil, headerFields: nil))
        return (response, Data(#"{"error":{"code":\#(status),"message":"feedback error"}}"#.utf8))
      }
      do {
        _ = try await makeClient().submitGenerationFeedback(feedback)
        XCTFail("Expected API error")
      } catch let error as OpenRouterError {
        guard case .apiError(let actual, let code, let message, _) = error else {
          return XCTFail("Unexpected error: \(error)")
        }
        XCTAssertEqual(actual, status)
        XCTAssertEqual(code, status)
        XCTAssertEqual(message, "feedback error")
      }
    }
  }

  func testSubmitFeedbackConnectionRetriesAreOptIn() async throws {
    let feedback = SubmitGenerationFeedbackRequest(generationID: "gen-example", category: "other")
    let backoff = RetryPolicy.backoff(
      maxAttempts: 2, initialDelay: 0, maxDelay: 0, exponent: 1, retryStatusCodes: [],
      retryConnectionErrors: true)
    for retries in [nil, backoff] as [RetryPolicy?] {
      let attempts = expectation(description: "Feedback attempts")
      attempts.expectedFulfillmentCount = retries == nil ? 1 : 2
      attempts.assertForOverFulfill = true
      URLProtocolGenerationsStub.handler = { _ in
        attempts.fulfill()
        throw URLError(.timedOut)
      }
      do {
        _ = try await makeClient().submitGenerationFeedback(
          feedback, options: retries.map { RequestOptions(retries: $0) })
        XCTFail("Expected timeout")
      } catch let error as URLError {
        XCTAssertEqual(error.code, .timedOut)
      }
      await fulfillment(of: [attempts], timeout: 1)
    }
  }

  func testFeedbackRequiresPositiveConfirmation() throws {
    for json in [#"{"data":{}}"#, #"{"data":{"success":false}}"#] {
      XCTAssertThrowsError(
        try JSONDecoder().decode(SubmitGenerationFeedbackResponse.self, from: Data(json.utf8)))
    }
  }

  private func makeClient() -> OpenRouterClient {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [URLProtocolGenerationsStub.self]
    return OpenRouterClient(
      apiKey: "test-key",
      configuration: .init(
        baseURL: URL(string: "https://openrouter.ai/api/v1")!, httpReferer: "https://example.com",
        appTitle: "Test App"),
      session: URLSession(configuration: config)
    )
  }
}

private final class URLProtocolGenerationsStub: URLProtocol {
  static nonisolated(unsafe) var handler:
    (@Sendable (URLRequest) throws -> (HTTPURLResponse, Data))?
  static func register() { _ = URLProtocol.registerClass(URLProtocolGenerationsStub.self) }
  static func unregister() {
    URLProtocol.unregisterClass(URLProtocolGenerationsStub.self)
    handler = nil
  }
  override class func canInit(with request: URLRequest) -> Bool { true }
  override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
  override func startLoading() {
    guard let handler = Self.handler else {
      client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
      return
    }
    do {
      let (response, data) = try handler(request)
      client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
      client?.urlProtocol(self, didLoad: data)
      client?.urlProtocolDidFinishLoading(self)
    } catch { client?.urlProtocol(self, didFailWithError: error) }
  }
  override func stopLoading() {}
}
