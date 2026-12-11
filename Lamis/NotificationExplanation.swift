//
//  NotificationExplanation.swift
//  Wahj
//
//  Nujaima explains notifications before iOS asks. iOS's permission prompt appears only after
//  "Allow" here, and this explanation appears only when the person actively wants
//  notifications:
//    - reminders: saving a habit with its reminder on (Wahj/AddHabitView.swift)
//    - Friends: starting or joining a journey (Lamis/RootView.swift, Mays/FriendsTab.swift)
//  "Not now" (or swiping the sheet away) carries on without asking; the explanation comes back
//  only at the next such moment, never at random. Background scheduling
//  (Shared/NujaimaNotifications.swift) and arriving encouragements (Shared/SharedJourneys.swift)
//  never ask.
//

import SwiftUI
import UserNotifications

enum NotificationExplanation {
    enum Context {
        case reminder   // a habit's reminder
        case friends    // encouragement from friends in a journey
    }

    // Explain first only when iOS hasn't asked yet and the person wants notifications now.
    static func shouldAsk(status: UNAuthorizationStatus, wantsNotifications: Bool) -> Bool {
        wantsNotifications && status == .notDetermined
    }

    static func currentStatus() async -> UNAuthorizationStatus {
        await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
    }

    // The only place Wahj asks iOS for permission (after "Allow" on the explanation).
    static func requestPermission() async {
        _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
    }
}

extension View {
    // Shows the explanation; `onFinish` runs once it closes, whichever way (allowed, "Not now" or swiped away).
    func notificationExplanation(_ context: NotificationExplanation.Context, isPresented: Binding<Bool>,
                                 onFinish: @escaping () -> Void = {}) -> some View {
        sheet(isPresented: isPresented, onDismiss: onFinish) {
            NotificationExplanationView(context: context, isPresented: isPresented)
        }
    }
}

// Ask the shared explanation for Friends (RootView presents it): when a journey is started or joined.
private struct AskFriendsNotificationsKey: EnvironmentKey {
    static let defaultValue: @MainActor () -> Void = {}
}

extension EnvironmentValues {
    var askForFriendsNotifications: @MainActor () -> Void {
        get { self[AskFriendsNotificationsKey.self] }
        set { self[AskFriendsNotificationsKey.self] = newValue }
    }
}

private struct NotificationExplanationView: View {
    let context: NotificationExplanation.Context
    @Binding var isPresented: Bool
    @State private var isAsking = false

    private var title: String {
        switch context {
        case .reminder: String(localized: "خل نجيمة تذكرك")
        case .friends: String(localized: "اعرف لما أصدقائك يشجعونك")
        }
    }

    private var message: String {
        switch context {
        case .reminder: String(localized: "نذكرك بوقت عادتك، ونرسل لك تنبيه بالليل لو باقي شي ما سويته. تقدر تغيرها من إعدادات جوالك متى ما بغيت.")
        case .friends: String(localized: "نرسل لك تنبيه لما أحد من أصدقائك يشجعك في رحلتكم، ونذكرك بعاداتك. تقدر تغيرها من إعدادات جوالك متى ما بغيت.")
        }
    }

    private var sample: String {
        switch context {
        case .reminder: String(localized: "حان وقت «قراءة»، إنجاز واحد ويضوي جزء جديد من نجمتك")
        case .friends: String(localized: "صديقك يشجعك في «المشي». كملوا نجمتكم سوا!")
        }
    }

    var body: some View {
        VStack(spacing: 18) {
            Image("starWink")
                .resizable()
                .scaledToFit()
                .frame(width: 96, height: 96)
                .accessibilityHidden(true)

            // What a notification will look like.
            HStack(alignment: .top, spacing: 10) {
                Image("starWink")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 30, height: 30)
                    .padding(4)
                    .background(AppTheme.background, in: RoundedRectangle(cornerRadius: 9))
                VStack(alignment: .leading, spacing: 3) {
                    HStack {
                        Text("وهج").font(.footnote.weight(.semibold))
                        Spacer()
                        Text("الحين").font(.caption2).foregroundStyle(AppTheme.textSecondary)
                    }
                    Text(sample)
                        .font(.footnote)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(12)
            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(AppTheme.border, lineWidth: 1))
            .accessibilityElement(children: .combine)

            VStack(spacing: 8) {
                Text(title)
                    .font(.title2.bold())
                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)

            Button {
                guard !isAsking else { return }
                isAsking = true
                Task {
                    await NotificationExplanation.requestPermission()
                    isPresented = false
                }
            } label: {
                Text("تفعيل التنبيهات")
                    .font(.headline)
                    .foregroundStyle(AppTheme.background)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 56)
                    .background(AppTheme.accent, in: Capsule())
            }
            .buttonStyle(.plain)
            .disabled(isAsking)

            Button("مو الحين") { isPresented = false }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppTheme.accent)
                .frame(minHeight: 44)
                .disabled(isAsking)
        }
        .foregroundStyle(AppTheme.text)
        .padding(.horizontal, 24)
        .padding(.top, 28)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { SpaceBackground() }
        .environment(\.layoutDirection, appLayoutDirection)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
}
