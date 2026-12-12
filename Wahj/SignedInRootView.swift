//
//  SignedInRootView.swift
//  Wahj
//
//  What a signed-in account sees: onboarding the first time, then the tabs.
//  Its @AppStorage values come from that account's own defaults (set by ContentView).
//

import SwiftUI

struct SignedInRootView: View {
    let accountID: String

    @Environment(HabitStore.self) private var store

    // تتفعّل بعد إضافة أول عادة من صفحات البداية.
    @AppStorage("hasCompletedOnboarding")
    private var hasCompletedOnboarding = false

    @State private var showLegacyQuestion = false

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                RootView()
            } else if store.isRestoringAccount {
                // Waiting for this account's data (e.g. first sign-in on a new device),
                // so a returning user never sees onboarding. New users go on to onboarding.
                ZStack {
                    SpaceBackground()
                    ProgressView().tint(AppTheme.text)
                }
            } else {
                // The original first-time flow (restored at Lamis's request, 2026-12-12): look and
                // name, then the welcome pages (with the constellation step indicator), the star and
                // the first habit. The Phase 3 guided onboarding (Lamis/GuidedOnboarding.swift) is unused.
                OnboardingView()
            }
        }
        .onAppear {
            showLegacyQuestion = LegacyHabitMigration.hasUnclaimedData(
                for: HabitStore.accountDefaults(for: accountID)
            )
        }
        // بيانات محفوظة على الجهاز قبل فصل الحسابات: ما نضيفها لأي حساب بدون موافقة.
        .alert("عادات محفوظة على هذا الجهاز", isPresented: $showLegacyQuestion) {
            Button("أضفها لحسابي") {
                LegacyHabitMigration.claim(
                    accountID: accountID,
                    account: HabitStore.accountDefaults(for: accountID),
                    into: store
                )
            }
            Button(byGender(male: String(localized: "لا، ابدأ من جديد"), female: String(localized: "لا، ابدئي من جديد")), role: .cancel) {
                LegacyHabitMigration.decline(account: HabitStore.accountDefaults(for: accountID))
            }
        } message: {
            Text(byGender(male: String(localized: "لقينا عادات محفوظة على هذا الجهاز من قبل ما تسجل دخولك. تبي تضيفها لحسابك؟ تبقى محفوظة على الجهاز في الحالتين."), female: String(localized: "لقينا عادات محفوظة على هذا الجهاز من قبل ما تسجلين دخولك. تبين تضيفينها لحسابك؟ تبقى محفوظة على الجهاز في الحالتين.")))
        }
    }
}
