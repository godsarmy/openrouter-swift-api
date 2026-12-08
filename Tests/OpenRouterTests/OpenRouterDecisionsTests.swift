import Foundation
import OpenRouter
import XCTest

#if canImport(FoundationNetworking)
  import FoundationNetworking
#endif

final class OpenRouterDecisionsTests: XCTestCase {
  private let input = DecisionsRequest(
    model: "typesafe/jev",
    state: .object(["ticket": .string("A report")]),
    questions: [
      "check": .noul(criteria: .init(whenTrue: .string("confirmed"), whenFalse: .null)),
      "pick": .choice(criteria: ["a": .null]),
      "rank": .score(criteria: [.string("low"), .string("high")]),
      "locate": .box(instructions: .string("Find the title")),
    ],
    assets: ["image": .init(format: "png", dataBase64: "AA==")])

  func testRoutesAndTypedAnswers() async throws {
    let client = makeClient()
    let systemOne = try await client.systemOne.create(
      input, options: .init(extraHeaders: ["X-Expected-Path": "/api/v1/systemone"]))
    let alpha = try await client.alpha.decisions.create(
      input, options: .init(extraHeaders: ["X-Expected-Path": "/api/alpha/decisions"]))
    let proxy = try await client.alpha.decisions.create(
      input,
      options: .init(
        baseURL: URL(string: "https://proxy.example.com/open%20router/api/v1/"),
        extraHeaders: ["X-Expected-Path": "/open%20router/api/alpha/decisions"]))
    XCTAssertEqual(systemOne, alpha)
    XCTAssertEqual(alpha, proxy)
    XCTAssertEqual(alpha.answers["check"], .noul(0.9, confidence: 0.8))
    XCTAssertEqual(alpha.answers["pick"], .choice("a", confidence: nil, probabilities: ["a": 1]))
    XCTAssertEqual(
      alpha.answers["rank"],
      .score(1, confidence: nil, probabilities: nil, legend: ["1": .string("high")]))
    guard case .box(let box, nil) = alpha.answers["locate"] else {
      return XCTFail("Expected a box answer")
    }
    XCTAssertEqual(box.right, 1)
    XCTAssertEqual(alpha.answers["refused"], .refusal)
    XCTAssertEqual(
      alpha.answers["future"], .unknown(.object(["type": .string("new"), "extra": .bool(true)])))
    XCTAssertEqual(alpha.usage.inputTokensDetails?.cachedTokens, 2)
    XCTAssertEqual(alpha.annotations?.first?.urlCitation.url, "https://example.com")
  }

  func testInvalidAlphaBaseAndAPIError() async throws {
    let client = makeClient()
    do {
      _ = try await client.createAlphaDecision(
        input, options: .init(baseURL: URL(string: "https://proxy.example.com/custom")))
      XCTFail("Expected invalid alpha base")
    } catch let error as OpenRouterError {
      guard case .invalidURL = error else { return XCTFail("Expected invalidURL") }
    }
    do {
      _ = try await client.createAlphaDecision(
        input,
        options: .init(extraHeaders: [
          "X-Expected-Path": "/api/alpha/decisions", "X-Return-Error": "true",
        ]))
      XCTFail("Expected API error")
    } catch let error as OpenRouterError {
      XCTAssertEqual(error.statusCode, 400)
    }
  }

  private func makeClient() -> OpenRouterClient {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [DecisionsOfflineProtocol.self]
    return OpenRouterClient(apiKey: "test-key", session: URLSession(configuration: config))
  }
}

private final class DecisionsOfflineProtocol: URLProtocol {
  override class func canInit(with request: URLRequest) -> Bool { true }
  override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

  override func startLoading() {
    do {
      let url = try XCTUnwrap(request.url)
      let path = URLComponents(url: url, resolvingAgainstBaseURL: false)?.percentEncodedPath
      XCTAssertEqual(path, request.value(forHTTPHeaderField: "X-Expected-Path"))
      XCTAssertEqual(request.httpMethod, "POST")
      XCTAssertEqual(request.value(forHTTPHeaderField: "Authorization"), "Bearer test-key")
      let body = try XCTUnwrap(JSONSerialization.jsonObject(with: requestBody()) as? [String: Any])
      let questions = try XCTUnwrap(body["questions"] as? [String: [String: Any]])
      XCTAssertEqual(questions["check"]?["type"] as? String, "noul")
      XCTAssertNil(questions["check"]?["instructions"])
      XCTAssertTrue((questions["check"]?["criteria"] as? [String: Any])?["false"] is NSNull)
      XCTAssertEqual(questions["pick"]?["type"] as? String, "choice")
      XCTAssertEqual(questions["rank"]?["criteria"] as? [String], ["low", "high"])
      XCTAssertEqual(questions["locate"]?["type"] as? String, "box")
      XCTAssertEqual(
        body["assets"] as? [String: [String: String]],
        [
          "image": ["type": "image", "format": "png", "data_base64": "AA=="]
        ])
      let failure = request.value(forHTTPHeaderField: "X-Return-Error") == "true"
      let json =
        failure
        ? #"{"error":{"code":400,"message":"Invalid request"}}"#
        : """
        {"model":"typesafe/jev","answers":{
          "check":{"type":"noul","noul":0.9,"confidence":0.8},
          "pick":{"type":"choice","choice":"a","probabilities":{"a":1}},
          "rank":{"type":"score","score":1,"legend":{"1":"high"}},
          "locate":{"type":"box","box":{"top":0,"bottom":1,"left":0,"right":1}},
          "refused":{"type":"refusal"},"future":{"type":"new","extra":true}},
         "usage":{"input_tokens":4,"output_tokens":2,"input_tokens_details":{"cached_tokens":2}},
         "annotations":[{"type":"url_citation","url_citation":{"url":"https://example.com"}}]}
        """
      let response = try XCTUnwrap(
        HTTPURLResponse(
          url: url, statusCode: failure ? 400 : 200, httpVersion: nil,
          headerFields: ["Content-Type": "application/json"]))
      client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
      client?.urlProtocol(self, didLoad: Data(json.utf8))
      client?.urlProtocolDidFinishLoading(self)
    } catch {
      client?.urlProtocol(self, didFailWithError: error)
    }
  }

  private func requestBody() -> Data {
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
    return data
  }

  override func stopLoading() {}
}
