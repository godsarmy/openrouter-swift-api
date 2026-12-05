import Foundation
import OpenRouter
import XCTest

#if canImport(FoundationNetworking)
  import FoundationNetworking
#endif

final class OpenRouterOAuthTests: XCTestCase {
  func testPublicKeysAndTokenExchange() async throws {
    let client = makeClient()
    let options = RequestOptions(extraHeaders: ["aUtHoRiZaTiOn": "Bearer override"])
    let jwks = try await client.oauth.jwks(options: options)
    XCTAssertEqual(jwks.keys.first?.kid, "signing-key")
    XCTAssertEqual(jwks.keys.first?.alg, "ES256")
    let request = OAuthTokenExchangeRequest(
      subjectToken: "a+b&c= 雪", federationPolicyID: "policy", scope: .management,
      requestAccessTokenType: true)
    let response = try await client.oauth.exchangeToken(request, options: options)
    XCTAssertEqual(response.accessToken, "short-lived-token")
    XCTAssertEqual(response.expiresIn, 900)
    XCTAssertEqual(response.scope, "management")
    var dumped = ""
    dump(request, to: &dumped)
    dump(response, to: &dumped)
    XCTAssertFalse(dumped.contains("a+b"))
    XCTAssertFalse(dumped.contains("short-lived-token"))
  }

  func testOAuthErrorAndOptionalFields() async throws {
    do {
      _ = try await makeClient(apiKey: nil).exchangeOAuthToken(
        .init(subjectToken: "rejected-token", federationPolicyID: "policy"))
      XCTFail("Expected OAuth error")
    } catch let error as OpenRouterError {
      XCTAssertEqual(
        error, .apiError(statusCode: 400, code: nil, message: "invalid_grant", rawBody: nil))
    }
  }

  func testSessionAuthorizationIsRejected() async throws {
    let client = makeClient(sessionAuthorization: true)
    do {
      _ = try await client.getOAuthJWKS()
      XCTFail("Expected session authorization rejection")
    } catch let error as OpenRouterError {
      XCTAssertEqual(error, .unauthenticatedSessionRequired)
    }
    do {
      _ = try await client.exchangeOAuthToken(
        .init(subjectToken: "jwt", federationPolicyID: "policy"))
      XCTFail("Expected session authorization rejection")
    } catch let error as OpenRouterError {
      XCTAssertEqual(error, .unauthenticatedSessionRequired)
    }
  }

  private func makeClient(
    apiKey: String? = "client-secret", sessionAuthorization: Bool = false
  ) -> OpenRouterClient {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [OAuthOfflineProtocol.self]
    if sessionAuthorization { config.httpAdditionalHeaders = ["authorization": "Bearer session"] }
    let session = URLSession(configuration: config)
    return apiKey.map { OpenRouterClient(apiKey: $0, session: session) }
      ?? OpenRouterClient(session: session)
  }
}

private final class OAuthOfflineProtocol: URLProtocol {
  override class func canInit(with request: URLRequest) -> Bool { true }
  override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

  override func startLoading() {
    do {
      let url = try XCTUnwrap(request.url)
      XCTAssertNil(request.value(forHTTPHeaderField: "Authorization"))
      XCTAssertNil(url.query)
      var status = 200
      let json: String
      switch (request.httpMethod, url.path) {
      case ("GET", "/api/v1/oauth/jwks"):
        XCTAssertNil(request.httpBody)
        XCTAssertNil(request.httpBodyStream)
        json =
          #"{"keys":[{"kid":"signing-key","alg":"ES256","crv":"P-256","kty":"EC","use":"sig","x":"x","y":"y"}]}"#
      case ("POST", "/api/v1/oauth/token"):
        XCTAssertEqual(
          request.value(forHTTPHeaderField: "Content-Type"), "application/x-www-form-urlencoded")
        let body = requestBody()
        let prefix =
          "grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Atoken-exchange"
          + "&subject_token_type=urn%3Aietf%3Aparams%3Aoauth%3Atoken-type%3Ajwt"
        if body.contains("rejected-token") {
          XCTAssertEqual(body, prefix + "&subject_token=rejected-token&federation_policy_id=policy")
          status = 400
          json = #"{"error":"invalid_grant","error_description":"Rejected rejected-token"}"#
        } else {
          XCTAssertEqual(
            body,
            prefix + "&subject_token=a%2Bb%26c%3D+%E9%9B%AA&federation_policy_id=policy"
              + "&scope=management&requested_token_type=urn%3Aietf%3Aparams%3Aoauth%3Atoken-type%3Aaccess_token"
          )
          json =
            #"{"access_token":"short-lived-token","issued_token_type":"urn:ietf:params:oauth:token-type:access_token","token_type":"Bearer","expires_in":900,"scope":"management"}"#
        }
      default:
        XCTFail("Unexpected OAuth request")
        throw URLError(.badURL)
      }
      let response = try XCTUnwrap(
        HTTPURLResponse(
          url: url, statusCode: status, httpVersion: nil,
          headerFields: ["Content-Type": "application/json"]))
      client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
      client?.urlProtocol(self, didLoad: Data(json.utf8))
      client?.urlProtocolDidFinishLoading(self)
    } catch {
      client?.urlProtocol(self, didFailWithError: error)
    }
  }

  private func requestBody() -> String {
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
    return String(decoding: data, as: UTF8.self)
  }

  override func stopLoading() {}
}
