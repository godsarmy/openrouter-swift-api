import Foundation
import OpenRouter
import XCTest

#if canImport(FoundationNetworking)
  import FoundationNetworking
#endif

final class OpenRouterModelDiscoveryTests: XCTestCase {
  func testAudioDiscovery() async throws {
    let audio = makeClient().audio
    let speech = try await audio.listSpeechModels()
    let transcription = try await audio.listTranscriptionModels()
    for page in [speech, transcription] {
      XCTAssertEqual(page.data.first?.endpoints.first?.providerSlug, "example")
      XCTAssertEqual(page.data.first?.inputModalities.first?.type, "audio")
    }
    let speechModel = try await audio.getSpeechModel(author: "a/b", slug: "c?#")
    let transcriptionModel = try await audio.getTranscriptionModel(author: "a/b", slug: "c?#")
    XCTAssertEqual(speechModel.outputModalities.first?.type, "speech")
    XCTAssertEqual(transcriptionModel.outputModalities.first?.type, "transcription")
    XCTAssertNotNil(speechModel.outputModalities.first?.supportedParameters?["voice"])
  }

  func testRerankDiscoveryPagination() async throws {
    let page = try await makeClient().rerank.listModels(offset: 2, limit: 1)
    XCTAssertEqual(page.totalCount, 4)
    XCTAssertEqual(page.links.next, "/api/v1/rerank/models?offset=3&limit=1")
    XCTAssertEqual(page.data.first?.id, "example/rerank")
    XCTAssertEqual(page.data.first?.outputModalities?.first?.type, "rerank")
  }

  private func makeClient() -> OpenRouterClient {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [ModelDiscoveryOfflineProtocol.self]
    return OpenRouterClient(apiKey: "test-key", session: URLSession(configuration: config))
  }
}

private final class ModelDiscoveryOfflineProtocol: URLProtocol {
  override class func canInit(with request: URLRequest) -> Bool { true }
  override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

  override func startLoading() {
    do {
      let url = try XCTUnwrap(request.url)
      let components = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))
      XCTAssertEqual(request.httpMethod, "GET")
      let path = components.percentEncodedPath
      let json: String
      if path == "/api/v1/rerank/models" {
        XCTAssertEqual(request.value(forHTTPHeaderField: "Authorization"), "Bearer test-key")
        XCTAssertEqual(components.query, "offset=2&limit=1")
        json = """
          {"data":[{"id":"example/rerank","output_modalities":[{"type":"rerank","supported_parameters":{}}]}],
           "total_count":4,"links":{"next":"/api/v1/rerank/models?offset=3&limit=1"}}
          """
      } else {
        XCTAssertNil(request.value(forHTTPHeaderField: "Authorization"))
        XCTAssertNil(components.query)
        let kind = path.contains("/speech/") ? "speech" : "transcription"
        let route = kind == "speech" ? "speech" : "transcriptions"
        let root = "/api/v1/audio/\(route)/models"
        XCTAssertTrue(path == root || path == root + "/a%2Fb/c%3F%23")
        let input =
          #"[{"type":"audio","supported_inputs":{"sources":{"type":"enum","values":["url"]}}}]"#
        let output = #"[{"type":"\#(kind)","supported_parameters":{"voice":{"type":"unknown"}}}]"#
        let model = """
          {"id":"example/model","name":"Example","description":"Example model","created":0,
           "input_modalities":\(input),"output_modalities":\(output),"endpoints":[
             {"provider_name":"Example","provider_slug":"example",
              "input_modalities":\(input),"output_modalities":\(output)}]}
          """
        json = path == root ? #"{"data":[\#(model)]}"# : model
      }
      let response = try XCTUnwrap(
        HTTPURLResponse(
          url: url, statusCode: 200, httpVersion: nil,
          headerFields: ["Content-Type": "application/json"]))
      client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
      client?.urlProtocol(self, didLoad: Data(json.utf8))
      client?.urlProtocolDidFinishLoading(self)
    } catch {
      client?.urlProtocol(self, didFailWithError: error)
    }
  }

  override func stopLoading() {}
}
