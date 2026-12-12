import Foundation
import OpenRouter
import XCTest

#if canImport(FoundationNetworking)
  import FoundationNetworking
#endif

final class OpenRouterMediaJobTests: XCTestCase {
  func testImageJob() async throws {
    let images = makeClient().images
    let submitted = try await images.createJob(.init(model: "test/image", prompt: "hello"))
    XCTAssertEqual(submitted.status, "pending")
    XCTAssertNil(submitted.urls)
    let completed = try await images.getJob(id: submitted.id)
    XCTAssertEqual(completed.status, "completed")
    XCTAssertEqual(completed.urls, ["https://download.example/image"])
    XCTAssertEqual(completed.usage?.totalTokens, 4)
  }

  func testSpeechJobAndStatusOnlyResponse() async throws {
    let audio = makeClient().audio
    let submitted = try await audio.createSpeechJob(
      .init(model: "test/speech", input: "hello", voice: "example"))
    XCTAssertEqual(submitted.status, "pending")
    let completed = try await audio.getSpeechJob(id: submitted.id)
    XCTAssertEqual(completed.generationID, submitted.generationID)
    XCTAssertEqual(completed.mediaType, "audio/mpeg")
    XCTAssertEqual(completed.usage?.inputCharacters, 5)
    XCTAssertNil(completed.url)
    XCTAssertNil(completed.expiresAt)
    let failed = try await audio.getSpeechJob(id: "failed")
    XCTAssertEqual(failed.status, "failed")
    XCTAssertEqual(failed.error, "Storage unavailable")
  }

  private func makeClient() -> OpenRouterClient {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [MediaJobOfflineProtocol.self]
    return OpenRouterClient(apiKey: "test-key", session: URLSession(configuration: configuration))
  }
}

private final class MediaJobOfflineProtocol: URLProtocol {
  override class func canInit(with request: URLRequest) -> Bool { true }
  override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

  override func startLoading() {
    do {
      let url = try XCTUnwrap(request.url)
      let path = URLComponents(url: url, resolvingAgainstBaseURL: false)?.percentEncodedPath
      XCTAssertEqual(request.value(forHTTPHeaderField: "Authorization"), "Bearer test-key")
      let image = "/api/v1/images/jobs"
      let speech = "/api/v1/audio/speech/jobs"
      let status: Int
      let payload: String
      switch (request.httpMethod, path) {
      case ("POST", image):
        let body = try requestBody()
        XCTAssertEqual(body["prompt"] as? String, "hello")
        XCTAssertEqual(body["stream"] as? Bool, false)
        status = 202
        payload =
          #"{"id":"image/a","polling_url":"https://openrouter.ai/api/v1/images/jobs/image%2Fa","status":"pending"}"#
      case ("GET", image + "/image%2Fa"):
        status = 200
        payload =
          #"{"id":"image/a","polling_url":"https://openrouter.ai/api/v1/images/jobs/image%2Fa","status":"completed","urls":["https://download.example/image"],"expires_at":123,"usage":{"prompt_tokens":1,"completion_tokens":3,"total_tokens":4}}"#
      case ("POST", speech):
        let body = try requestBody()
        XCTAssertEqual(body["input"] as? String, "hello")
        XCTAssertEqual(body["voice"] as? String, "example")
        status = 202
        payload =
          #"{"id":"speech/a","generation_id":"gen","polling_url":"https://openrouter.ai/api/v1/audio/speech/jobs/speech%2Fa","status":"pending"}"#
      case ("GET", speech + "/speech%2Fa"):
        status = 200
        payload =
          #"{"id":"speech/a","generation_id":"gen","polling_url":"https://openrouter.ai/api/v1/audio/speech/jobs/speech%2Fa","status":"completed","media_type":"audio/mpeg","usage":{"input_characters":5,"cost":null}}"#
      case ("GET", speech + "/failed"):
        status = 200
        payload =
          #"{"id":"failed","generation_id":"failed","polling_url":"https://openrouter.ai/api/v1/audio/speech/jobs/failed","status":"failed","error":"Storage unavailable"}"#
      default:
        XCTFail("Unexpected media job request")
        throw URLError(.badURL)
      }
      let response = try XCTUnwrap(
        HTTPURLResponse(
          url: url, statusCode: status, httpVersion: nil,
          headerFields: ["Content-Type": "application/json"]))
      client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
      client?.urlProtocol(self, didLoad: Data(payload.utf8))
      client?.urlProtocolDidFinishLoading(self)
    } catch {
      client?.urlProtocol(self, didFailWithError: error)
    }
  }

  private func requestBody() throws -> [String: Any] {
    var data = request.httpBody ?? Data()
    if let stream = request.httpBodyStream {
      stream.open()
      defer { stream.close() }
      var buffer = [UInt8](repeating: 0, count: 1024)
      while stream.hasBytesAvailable {
        let count = stream.read(&buffer, maxLength: buffer.count)
        if count <= 0 { break }
        data.append(contentsOf: buffer.prefix(count))
      }
    }
    return try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
  }

  override func stopLoading() {}
}
