//
//  AppleTokenRevocation.swift
//  Wahj
//
//  Account deletion's first step: Wahj's Sign in with Apple authorization is revoked with
//  Apple before anything is deleted. The app asks Apple for a fresh one-time authorization
//  code (Apple's sheet) and sends it, with the app's own ID, to Wahj's revocation function
//  (Netlify; built on the phase1/apple-token-revocation branch). The function holds the private
//  key and asks Apple to revoke. Nothing secret is in the app; the code is used once and never
//  stored or logged.
//
//  Until the function is deployed, `endpoint` is nil and deletion works as before: the welcome
//  screen tells the user how to stop using Sign in with Apple in iPhone Settings.
//

import Foundation
import AuthenticationServices
import UIKit

enum AppleTokenRevocation {
    // The deployed function, e.g. https://<site>.netlify.app/.netlify/functions/revoke-apple.
    // Set only after Lamis deploys it.
    static let endpoint: URL? = nil

    enum Failure: Error, Equatable {
        case cancelled          // the user closed Apple's sheet
        case noCode             // Apple gave no authorization code
        case server(Int)        // the function answered with an error status
        case network            // no answer (offline, timeout)
    }

    // Only accounts created with Sign in with Apple have something to revoke ("local" doesn't).
    static func applies(to owner: String, endpoint: URL?) -> Bool {
        endpoint != nil && owner.hasPrefix(AppIdentity.owner(forAppleUser: ""))
    }

    // The request the function expects (its contract is in AGENTS.md).
    static func request(code: String, clientID: String, endpoint: URL) -> URLRequest {
        var request = URLRequest(url: endpoint, timeoutInterval: 20)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: ["authorizationCode": code,
                                                                        "clientID": clientID])
        return request
    }

    // Sends the code; succeeds only on 200.
    static func send(code: String, clientID: String, endpoint: URL, session: URLSession = .shared) async throws {
        let response: URLResponse
        do {
            (_, response) = try await session.data(for: request(code: code, clientID: clientID, endpoint: endpoint))
        } catch {
            throw Failure.network
        }
        guard let http = response as? HTTPURLResponse else { throw Failure.network }
        guard http.statusCode == 200 else { throw Failure.server(http.statusCode) }
    }

    // The whole step: a fresh code from Apple, then the function.
    @MainActor
    static func revoke(endpoint: URL) async throws {
        let code = try await FreshAppleAuthorization().code()
        try await send(code: code, clientID: Bundle.main.bundleIdentifier ?? "", endpoint: endpoint)
    }
}

// Asks Apple (its own sheet) for a fresh authorization code for the signed-in Apple ID.
@MainActor
private final class FreshAppleAuthorization: NSObject, ASAuthorizationControllerDelegate,
                                             ASAuthorizationControllerPresentationContextProviding {
    private var continuation: CheckedContinuation<String, Error>?

    func code() async throws -> String {
        try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            let request = ASAuthorizationAppleIDProvider().createRequest()
            let controller = ASAuthorizationController(authorizationRequests: [request])
            controller.delegate = self
            controller.presentationContextProvider = self
            controller.performRequests()
        }
    }

    nonisolated func authorizationController(controller: ASAuthorizationController,
                                             didCompleteWithAuthorization authorization: ASAuthorization) {
        let data = (authorization.credential as? ASAuthorizationAppleIDCredential)?.authorizationCode
        MainActor.assumeIsolated {
            if let data, let code = String(data: data, encoding: .utf8), !code.isEmpty {
                continuation?.resume(returning: code)
            } else {
                continuation?.resume(throwing: AppleTokenRevocation.Failure.noCode)
            }
            continuation = nil
        }
    }

    nonisolated func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        let cancelled = (error as? ASAuthorizationError)?.code == .canceled
        MainActor.assumeIsolated {
            continuation?.resume(throwing: cancelled ? AppleTokenRevocation.Failure.cancelled
                                                     : AppleTokenRevocation.Failure.noCode)
            continuation = nil
        }
    }

    nonisolated func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        MainActor.assumeIsolated {
            let windows = UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .flatMap(\.windows)
            return windows.first(where: \.isKeyWindow) ?? windows.first ?? ASPresentationAnchor()
        }
    }
}
