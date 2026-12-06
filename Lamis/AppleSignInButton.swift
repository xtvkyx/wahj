//
//  AppleSignInButton.swift
//  Wahj
//
//  Apple's system-provided Sign in with Apple button (SignInWithAppleButton, which is
//  ASAuthorizationAppleIDButton), as the Human Interface Guidelines recommend: iOS
//  draws the Apple logo, the title (localized by the system), the proportions and the
//  accessibility label. Wahj only picks the style for the background behind it and
//  the size and corner shape.
//
//  iOS picks the system button's language once, when the app starts. After switching
//  Wahj's language, the system button keeps the old one until the next launch, so until
//  then a custom button in the HIG's style is shown instead: Apple's official logo
//  artwork (Medium, from Apple Design Resources, in Assets) with Apple's title in Wahj's
//  language. Both buttons send the same request and return the same result.
//

import SwiftUI
import AuthenticationServices
import UIKit

struct AppleSignInButton: View {
    let onCompletion: (Result<ASAuthorization, Error>) -> Void

    @Environment(\.colorScheme) private var colorScheme
    @AppStorage(AppLanguage.storageKey, store: .standard) private var language = AppLanguage.arabic

    var body: some View {
        if Self.usesSystemButton(systemLanguage: Self.systemButtonLanguage, appLanguage: language) {
            SignInWithAppleButton(.signIn) { request in
                Self.configure(request)
            } onCompletion: { result in
                onCompletion(result)
            }
            // White on Wahj's dark night background, black on the light one.
            .signInWithAppleButtonStyle(colorScheme == .dark ? .white : .black)
            // Larger than Apple's minimum (140 × 30 pt); a full pill like Wahj's other buttons.
            .frame(width: 280, height: 56)
            .clipShape(Capsule())
        } else {
            CustomAppleSignInButton(title: Self.title(for: language), onCompletion: onCompletion)
        }
    }

    // The one request both buttons send: Sign in with Apple, asking for the name.
    static func configure(_ request: ASAuthorizationAppleIDRequest) {
        request.requestedScopes = [.fullName]
    }

    // The language iOS gave the system button when the app started.
    static var systemButtonLanguage: String? {
        Bundle(for: ASAuthorizationAppleIDButton.self).preferredLocalizations.first
    }

    // The system button while it shows Wahj's language; the custom one until the next launch otherwise.
    static func usesSystemButton(systemLanguage: String?, appLanguage: AppLanguage) -> Bool {
        guard let systemLanguage else { return false }
        return Locale(identifier: systemLanguage).language.languageCode?.identifier == appLanguage.rawValue
    }

    // Apple's approved title, written as iOS writes it in each language.
    static func title(for language: AppLanguage) -> String {
        switch language {
        case .arabic: "تسجيل الدخول باستخدام Apple"
        case .english: "Sign in with Apple"
        }
    }
}

// The HIG's custom Sign in with Apple button: Apple's logo file at the button's full
// height (not cropped), the title in the same colour, black or white only.
private struct CustomAppleSignInButton: View {
    let title: String
    let onCompletion: (Result<ASAuthorization, Error>) -> Void

    @Environment(\.colorScheme) private var colorScheme
    @State private var coordinator = AppleSignInCoordinator()

    var body: some View {
        let dark = colorScheme == .dark
        Button {
            coordinator.start(onCompletion: onCompletion)
        } label: {
            HStack(spacing: 0) {
                // White logo on the black button, black logo on the white one.
                Image(dark ? "AppleSignInLogoBlack" : "AppleSignInLogoWhite")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 56)
                Text(verbatim: title)
                    // The size the system button draws its title at this height.
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(dark ? Color.black : Color.white)
                    .lineLimit(1)
                    // Longer titles (Arabic) shrink to fit, as the system button does.
                    .minimumScaleFactor(0.6)
            }
            // HIG: at least 8% of the width between the title and the trailing edge
            // (on both sides, so the logo and title stay centred like the system button's).
            .padding(.horizontal, 280 * 0.08)
            .frame(width: 280, height: 56)
            .background(dark ? Color.white : Color.black)
            // The logo file has a square background; the pill shape masks the whole button.
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: title))
        .accessibilityAddTraits(.isButton)
    }
}

// Runs the same Sign in with Apple request the system button sends and hands back its result.
private final class AppleSignInCoordinator: NSObject, ASAuthorizationControllerDelegate,
                                            ASAuthorizationControllerPresentationContextProviding {
    private var onCompletion: ((Result<ASAuthorization, Error>) -> Void)?

    func start(onCompletion: @escaping (Result<ASAuthorization, Error>) -> Void) {
        self.onCompletion = onCompletion
        let request = ASAuthorizationAppleIDProvider().createRequest()
        AppleSignInButton.configure(request)
        let controller = ASAuthorizationController(authorizationRequests: [request])
        controller.delegate = self
        controller.presentationContextProvider = self
        controller.performRequests()
    }

    func authorizationController(controller: ASAuthorizationController,
                                 didCompleteWithAuthorization authorization: ASAuthorization) {
        onCompletion?(.success(authorization))
        onCompletion = nil
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        onCompletion?(.failure(error))
        onCompletion = nil
    }

    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        let windows = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
        return windows.first(where: \.isKeyWindow) ?? windows.first ?? ASPresentationAnchor()
    }
}

#Preview {
    VStack(spacing: 20) {
        AppleSignInButton { _ in }
        AppleSignInButton { _ in }
            .environment(\.colorScheme, .dark)
            .padding()
            .background(Color.black)
    }
}
