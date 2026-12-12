//
//  UserGender.swift
//  Wahj
//
//  How Wahj addresses the person in Arabic (added 2026-12-12 at Lamis's request): ذكر or أنثى,
//  chosen at the start of onboarding, changeable in Settings, and asked once of existing users
//  who haven't chosen yet (RootView). Never guessed: until it's chosen, Wahj uses wording that
//  doesn't depend on it. English doesn't change (both Arabic forms have the same English).
//  Saved on this device (UserDefaults), like the appearance; no account or iCloud data changes.
//

import SwiftUI

enum UserGender: String, CaseIterable, Sendable {
    case male, female

    nonisolated static let storageKey = "userGender"

    // nil until the person has chosen.
    nonisolated static var current: UserGender? {
        UserDefaults.standard.string(forKey: storageKey).flatMap(UserGender.init(rawValue:))
    }

    var title: String {
        switch self {
        case .male: String(localized: "ذكر")
        case .female: String(localized: "أنثى")
        }
    }

    var symbol: String {
        switch self {
        case .male: "person"
        case .female: "person.fill"
        }
    }
}

// The Arabic wording for the person's gender. `unset` is used until they've chosen (wording
// that works for both); without it, the masculine form, the usual default for interface labels.
nonisolated func byGender(male: String, female: String, unset: String? = nil) -> String {
    switch UserGender.current {
    case .female: female
    case .male: male
    case nil: unset ?? male
    }
}

// The ذكر / أنثى choice: two large buttons, nothing selected until the person picks.
struct GenderChoice: View {
    @Binding var selection: String
    var height: CGFloat = 64

    var body: some View {
        HStack(spacing: 12) {
            ForEach(UserGender.allCases, id: \.self) { option in
                let isSelected = selection == option.rawValue
                Button {
                    selection = option.rawValue
                } label: {
                    Text(option.title)
                        .font(.headline)
                        .foregroundStyle(isSelected ? AppTheme.onAccent : AppTheme.text)
                        .frame(maxWidth: .infinity)
                        .frame(height: height)
                        .background(isSelected ? AppTheme.accent : AppTheme.surface,
                                    in: RoundedRectangle(cornerRadius: 18))
                        .overlay(RoundedRectangle(cornerRadius: 18)
                            .stroke(isSelected ? Color.clear : AppTheme.border, lineWidth: 1))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }
}

// Existing users who finished onboarding before this choice existed: asked once, nothing else
// changes (no onboarding restart, no data touched).
struct GenderPromptView: View {
    @AppStorage(UserGender.storageKey, store: .standard) private var gender = ""

    var body: some View {
        VStack(spacing: 18) {
            Image("starWink")
                .resizable()
                .scaledToFit()
                .frame(width: 86, height: 86)
                .accessibilityHidden(true)
            Text("كيف نخاطبك؟")
                .font(.title2.bold())
            Text("عشان نجيمة تكلمك بالصيغة الصح")
                .font(.subheadline)
                .foregroundStyle(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
            GenderChoice(selection: $gender)
                .padding(.top, 6)
            Text("تغييره متاح من الإعدادات متى ما احتجت")
                .font(.footnote)
                .foregroundStyle(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .foregroundStyle(AppTheme.text)
        .padding(.horizontal, 24)
        .padding(.top, 28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background { SpaceBackground() }
        .environment(\.layoutDirection, appLayoutDirection)
        .presentationDetents([.medium])
        .interactiveDismissDisabled(gender.isEmpty)
    }
}
