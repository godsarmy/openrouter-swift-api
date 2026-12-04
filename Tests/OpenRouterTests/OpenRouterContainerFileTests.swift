import Foundation
import OpenRouter
import XCTest

#if canImport(FoundationNetworking)
  import FoundationNetworking
#endif

final class OpenRouterContainerFileTests: XCTestCase {
  func testCursorAcrossEmptyPage() async throws {
    let files = makeClient().containers.files
    let first = try await files.list(containerID: "sess/a", limit: 2)
    XCTAssertTrue(first.hasMore)
    XCTAssertTrue(first.data.isEmpty)
    XCTAssertNil(first.firstID)
    let cursor = try XCTUnwrap(first.lastID)
    XCTAssertEqual(cursor, "scan/?+")
    let second = try await files.list(containerID: "sess/a", limit: 2, after: cursor)
    XCTAssertFalse(second.hasMore)
    XCTAssertEqual(second.data.first?.id, "file?#雪")
    XCTAssertEqual(second.data.first?.bytes, 4)
  }

  func testMetadataBinaryDownloadAndPromotion() async throws {
    let files = makeClient().containers.files
    let file = try await files.get(containerID: "sess/a", fileID: "file?#雪")
    XCTAssertEqual(file.containerID, "sess/a")
    XCTAssertEqual(file.createdAt, 1_755_640_000)
    XCTAssertEqual(file.path, "out/result.bin")

    let content = try await files.content(containerID: "sess/a", fileID: file.id)
    XCTAssertEqual(content.data, Data([0, 255, 128, 10]))
    XCTAssertEqual(content.contentType, "application/octet-stream")

    let promoted = try await files.promote(containerID: "sess/a", fileID: file.id)
    XCTAssertEqual(promoted.id, "or_file_durable")
    XCTAssertTrue(promoted.downloadable)
  }

  func testPromotionQuotaError() async throws {
    do {
      _ = try await makeClient().promoteContainerFile(containerID: "sess/a", fileID: "quota")
      XCTFail("Expected quota error")
    } catch let error as OpenRouterError {
      XCTAssertEqual(error.statusCode, 413)
      XCTAssertEqual(error.apiCode, 413)
    }
  }

  private func makeClient() -> OpenRouterClient {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [ContainerFileOfflineProtocol.self]
    return OpenRouterClient(apiKey: "workspace-key", session: URLSession(configuration: config))
  }
}

private final class ContainerFileOfflineProtocol: URLProtocol {
  override class func canInit(with request: URLRequest) -> Bool { true }
  override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

  override func startLoading() {
    do {
      let url = try XCTUnwrap(request.url)
      let components = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))
      XCTAssertEqual(request.value(forHTTPHeaderField: "Authorization"), "Bearer workspace-key")
      XCTAssertNil(request.httpBody)
      XCTAssertNil(request.httpBodyStream)
      let root = "/api/v1/containers/sess%2Fa/files"
      let item = root + "/file%3F%23%E9%9B%AA"
      let file =
        #"{"id":"file?#雪","object":"container.file","container_id":"sess/a","bytes":4,"created_at":1755640000,"path":"out/result.bin","source":"assistant"}"#
      var status = 200
      var contentType = "application/json"
      let data: Data
      switch (request.httpMethod, components.percentEncodedPath) {
      case ("GET", root):
        let items = components.queryItems ?? []
        if items.count == 1 {
          XCTAssertEqual(items, [.init(name: "limit", value: "2")])
          data = Data(
            #"{"object":"list","data":[],"first_id":null,"last_id":"scan/?+","has_more":true}"#.utf8
          )
        } else {
          XCTAssertEqual(
            items, [.init(name: "limit", value: "2"), .init(name: "after", value: "scan/?+")])
          XCTAssertTrue(components.percentEncodedQuery?.contains("%2B") == true)
          data = Data(
            #"{"object":"list","data":[\#(file)],"first_id":"file?#雪","last_id":"file?#雪","has_more":false}"#
              .utf8)
        }
      case ("GET", item):
        data = Data(file.utf8)
      case ("GET", item + "/content"):
        XCTAssertEqual(request.value(forHTTPHeaderField: "Accept"), "application/octet-stream")
        contentType = "application/octet-stream"
        data = Data([0, 255, 128, 10])
      case ("POST", item + "/promote"):
        data = Data(
          #"{"_shape":"openrouter","id":"or_file_durable","type":"file","filename":"out/result.bin","mime_type":"application/octet-stream","size_bytes":4,"created_at":"2026-08-23T00:00:00Z","downloadable":true}"#
            .utf8)
      case ("POST", root + "/quota/promote"):
        status = 413
        data = Data(#"{"error":{"code":413,"message":"Storage quota exceeded"}}"#.utf8)
      default:
        XCTFail("Unexpected container file request \(request)")
        throw URLError(.badURL)
      }
      let response = try XCTUnwrap(
        HTTPURLResponse(
          url: url, statusCode: status, httpVersion: nil,
          headerFields: ["Content-Type": contentType]))
      client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
      client?.urlProtocol(self, didLoad: data)
      client?.urlProtocolDidFinishLoading(self)
    } catch {
      client?.urlProtocol(self, didFailWithError: error)
    }
  }

  override func stopLoading() {}
}
