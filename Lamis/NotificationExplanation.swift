//
//  NotificationExplanation.swift
//  Wahj
//
//  Nujaima explains notifications before iOS asks. iOS's permission prompt appears only after
//  "Allow" here, and this explanation appears only when the person actively wants
//  notifications:
//    - reminders: saving a habit with its reminder on (Wahj/AddHabitView.swift)
//    - Friends: starting or joining a journey (Lamis/RootView.swift, Mays/FriendsTab.swift)
//  "Not now" (or swiping the sheet away) carries on without asking, and is remembered: after
//  that the explanation doesn't come back with new habits or journeys (decided by Lamis on
//  2026-12-11). It comes back only when the person explicitly asks for notifications: turning a
//  habit's reminder on in Add or Edit Habit, or tapping «الإشعارات» in Settings.
//  Background scheduling (Shared/NujaimaNotifications.swift) and arriving encouragements
//  (Shared/SharedJourneys.swift) never ask.
//

import SwiftUI
import UserNotifications

enum NotificationExplanation {
    enum Context {
        case reminder   // a habit's reminder
        case friends    // encouragement from friends in a journey
    }

    // Device-level: "Not now" was chosen (iOS permission is per device too).
    static let declinedKey = "notificationExplanationDeclined"

    static var declined: Bool {
        get { UserDefaults.standard.bool(forKey: declinedKey) }
        set { UserDefaults.standard.set(newValue, forKey: declinedKey) }
    }

    // Explain first only when iOS hasn't asked yet and the person wants notifications now.
    // After "Not now", only an explicit request (turning a reminder on, Settings) brings it back.
    static func shouldAsk(status: UNAuthorizationStatus, wantsNotifications: Bool,
                          declined: Bool = false, explicit: Bool = false) -> Bool {
        wantsNotifications && status == .notDetermined && (!declined || explicit)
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
        case .reminder: byGender(male: String(localized: "خل نجيمة تذكرك"), female: String(localized: "خلي نجيمة تذكرك"))
        case .friends: byGender(male: String(localized: "اعرف لما أصدقائك يشجعونك"),
                               female: String(localized: "اعرفي لما أصدقائك يشجعونك"))
        }
    }

    // One explanation for both kinds (Lamis, 2026-12-16): iOS asks once for all of Wahj's
    // notifications, so whichever screen comes first explains reminders and encouragement together.
    private var message: String {
        byGender(male: String(localized: "نذكرك بوقت عادتك، ونرسل لك تنبيه لما أحد من أصدقائك يشجعك. تفعيلها مرة وحدة يكفي للاثنين، وتقدر تغيرها من إعدادات جوالك متى ما بغيت."),
                 female: String(localized: "نذكرك بوقت عادتك، ونرسل لك تنبيه لما أحد من أصدقائك يشجعك. تفعيلها مرة وحدة يكفي للاثنين، وتقدرين تغيرينها من إعدادات جوالك متى ما بغيتي."))
    }

    // Both examples, the one for this moment first.
    private var samples: [String] {
        let reminder = String(localized: "حان وقت قراءة، إنجاز واحد ويضوي جزء جديد من نجمتك")
        // A friend's gender is never known: same wording as the real push (Shared/SharedJourneys.swift
        // cheerPushBodyKey), "أحد أصدقائك" rather than assuming "صديقك".
        let friends = String(localized: "أحد أصدقائك يشجعك في المشي. كملوا نجمتكم سوا!")
        return context == .reminder ? [reminder, friends] : [friends, reminder]
    }

    var body: some View {
        VStack(spacing: 18) {
            Image("starWink")
                .resizable()
                .scaledToFit()
                .frame(width: 96, height: 96)
                .accessibilityHidden(true)

            // What the notifications will look like: a reminder and an encouragement.
            ForEach(samples, id: \.self) { sample in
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
            }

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
        // Closed without "Allow" ("Not now" or swiped away): remember it.
        .onDisappear {
            if !isAsking { NotificationExplanation.declined = true }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { SpaceBackground() }
        .environment(\.layoutDirection, appLayoutDirection)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
}
