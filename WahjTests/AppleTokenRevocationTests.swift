//
//  AppleTokenRevocationTests.swift
//  WahjTests
//
//  The app side of Sign in with Apple revocation: which accounts it applies to, the request
//  sent to Wahj's revocation function, and how the function's answers are read. The function is
//  simulated (no network, no Apple); a live revocation needs the deployed function and a device.
//

import Foundation
import Testing
@testable import Wahj

// Answers every request with the status set for the test, and keeps the request.
final class StubRevocationServer: URLProtocol {
    nonisolated(unsafe) static var status = 200
    nonisolated(unsafe) static var failsToConnect = false
    nonisolated(unsafe) static var lastRequest: URLRequest?
    nonisolated(unsafe) static var lastBody: Data?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        Self.lastRequest = request
        Self.lastBody = request.httpBody ?? request.httpBodyStream.map { stream in
            stream.open(); defer { stream.close() }
            var data = Data(); var buffer = [UInt8](repeating: 0, count: 4096)
            while stream.hasBytesAvailable { let n = stream.read(&buffer, maxLength: buffer.count); if n <= 0 { break }; data.append(buffer, count: n) }
            return data
        }
        if Self.failsToConnect {
            client?.urlProtocol(self, didFailWithError: URLError(.notConnectedToInternet))
            return
        }
        let response = HTTPURLResponse(url: request.url!, statusCode: Self.status, httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data())
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

@MainActor
@Suite(.serialized)
struct AppleTokenRevocationTests {
    private let endpoint = URL(string: "https://example.invalid/.netlify/functions/revoke-apple")!

    private func session() -> URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubRevocationServer.self]
        return URLSession(configuration: configuration)
    }

    @Test func onlySignInWithAppleAccountsAreRevokedAndOnlyOnceDeployed() {
        #expect(AppleTokenRevocation.applies(to: AppIdentity.owner(forAppleUser: "001.abc"), endpoint: endpoint))
        #expect(!AppleTokenRevocation.applies(to: AppIdentity.localOwner, endpoint: endpoint))
        #expect(!AppleTokenRevocation.applies(to: AppIdentity.owner(forAppleUser: "001.abc"), endpoint: nil))
    }

    @Test func theRequestCarriesTheCodeAndTheAppIDAsJSON() throws {
        let request = AppleTokenRevocation.request(code: "c0de", clientID: "com.Lamis-AlJabli.wahj", endpoint: endpoint)
        #expect(request.httpMethod == "POST")
        #expect(request.value(forHTTPHeaderField: "Content-Type") == "application/json")
        let body = try #require(request.httpBody)
        let json = try #require(try JSONSerialization.jsonObject(with: body) as? [String: String])
        #expect(json == ["authorizationCode": "c0de", "clientID": "com.Lamis-AlJabli.wahj"])
    }

    @Test func onlyA200CountsAsRevoked() async throws {
        StubRevocationServer.failsToConnect = false
        StubRevocationServer.status = 200
        try await AppleTokenRevocation.send(code: "c0de", clientID: "com.Lamis-AlJabli.wahj",
                                            endpoint: endpoint, session: session())
        #expect(StubRevocationServer.lastRequest?.url == endpoint)

        for status in [400, 403, 500, 502] {
            StubRevocationServer.status = status
            await #expect(throws: AppleTokenRevocation.Failure.server(status)) {
                try await AppleTokenRevocation.send(code: "c0de", clientID: "com.Lamis-AlJabli.wahj",
                                                    endpoint: endpoint, session: session())
            }
        }
    }

    @Test func noConnectionIsANetworkFailure() async {
        StubRevocationServer.failsToConnect = true
        defer { StubRevocationServer.failsToConnect = false }
        await #expect(throws: AppleTokenRevocation.Failure.network) {
            try await AppleTokenRevocation.send(code: "c0de", clientID: "com.Lamis-AlJabli.wahj",
                                                endpoint: endpoint, session: session())
        }
    }
}
