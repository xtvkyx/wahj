//
//  GoogleSignInButton.swift
//  Wahj
//
//  A custom "Sign in with Google" button built the same way AppleSignInButton's custom
//  fallback is: the same 280×56 pill, the same title size/weight and 8%-width padding, so
//  the two buttons read as one family on the welcome screen. Google's HIG equivalent (the
//  branding guidelines at developers.google.com/identity/branding-guidelines) allows a
//  custom layout as long as the unmodified logo, its clear space and the two standard
//  color schemes are kept — this uses Google's own logo artwork (shipped inside the
//  GoogleSignIn SDK, copied into Assets) and its two official schemes (filled blue, and
//  white), alternating with light/dark the same way Apple's black/white pill does.
//
//  Wahj only draws this label; the sign-in request itself still goes through
//  GIDSignIn.sharedInstance, exactly as before.
//

import SwiftUI
import GoogleSignIn
import UIKit

struct WahjGoogleSignInButton: View {
    let onCompletion: (Result<GIDGoogleUser, Error>) -> Void

    @Environment(\.colorScheme) private var colorScheme
    @AppStorage(AppLanguage.storageKey, store: .standard) private var language = AppLanguage.arabic
    @State private var isSigningIn = false

    // Google's official colors (branding guidelines): the blue fill and the near-black label
    // on the white scheme (#3C4043), not plain black, so the text reads as Google's own.
    private static let googleBlue = Color(red: 0x42 / 255, green: 0x85 / 255, blue: 0xF4 / 255)
    private static let googleLabelGray = Color(red: 0x3C / 255, green: 0x40 / 255, blue: 0x43 / 255)

    var body: some View {
        let filled = colorScheme != .dark
        Button {
            signIn()
        } label: {
            HStack(spacing: 12) {
                // The G logo on its own light tile, as Google's guidelines require for
                // legibility on a colored background (and keep on the white one too, for the
                // same look in both schemes).
                ZStack {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(.white)
                        .frame(width: 36, height: 36)
                    Image("GoogleSignInLogo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                }
                Text(verbatim: Self.title(for: language))
                    // The same size the Apple pill uses for its title.
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(filled ? Color.white : Self.googleLabelGray)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            // Same HIG rule Apple's pill follows: 8% of the width as margin on each side.
            .padding(.horizontal, 280 * 0.08)
            .frame(width: 280, height: 56)
            .background(filled ? Self.googleBlue : Color.white)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .disabled(isSigningIn)
        .overlay {
            if isSigningIn {
                ProgressView()
                    .tint(filled ? .white : .black)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: Self.title(for: language)))
        .accessibilityAddTraits(.isButton)
    }

    // Google's own approved title, written as Google's SDK writes it in each language.
    static func title(for language: AppLanguage) -> String {
        switch language {
        case .arabic: "تسجيل الدخول باستخدام Google"
        case .english: "Sign in with Google"
        }
    }

    private func signIn() {
        guard !isSigningIn, let presenter = Self.presentingViewController else { return }
        isSigningIn = true
        GIDSignIn.sharedInstance.signIn(withPresenting: presenter) { result, error in
            isSigningIn = false
            if let error {
                // إذا المستخدم قفل النافذة بنفسه ما نعرض خطأ
                if let gidError = error as? GIDSignInError, gidError.code == .canceled { return }
                onCompletion(.failure(error))
                return
            }
            guard let user = result?.user else {
                onCompletion(.failure(UnexpectedGoogleSignInResult()))
                return
            }
            onCompletion(.success(user))
        }
    }

    private static var presentingViewController: UIViewController? {
        let windows = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
        return (windows.first(where: \.isKeyWindow) ?? windows.first)?.rootViewController
    }
}

private struct UnexpectedGoogleSignInResult: Error {}

#Preview {
    VStack(spacing: 20) {
        WahjGoogleSignInButton { _ in }
        WahjGoogleSignInButton { _ in }
            .environment(\.colorScheme, .dark)
            .padding()
            .background(Color.black)
    }
}
