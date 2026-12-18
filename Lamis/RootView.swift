import SwiftUI
import TipKit

// The app's main screen: switches pages from the bottom tab bar,
// shows the "missed habit" page when a day was missed,
// and congratulates the user when a habit's journey is complete.
struct RootView: View {
    @Environment(HabitStore.self) private var store
    @Environment(JourneyService.self) private var journeyService
    @Environment(InviteInbox.self) private var inviteInbox
    // Kept across the redraw after changing the color theme or the language.
    // Opens on Home (الرئيسية), including after signing in again.
    @SceneStorage("wahj.selectedTab") private var selectedTab = 0
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // Switching tabs (Lamis/TabSwitchTransition.swift): which way the pages drift.
    @State private var drift: (arrival: CGFloat, departure: CGFloat) = (0, 0)
    // A pushed screen (Add Habit, My Sky from Home, the Friends steps) hides the tab bar.
    @State private var tabBarHidden = false
    // The floating tab bar's height with its bottom padding, measured (it grows with text size).
    @State private var tabBarHeight: CGFloat = 0
    // ذكر / أنثى (Lamis/UserGender.swift): asked once of users who haven't chosen yet. Saved on the
    // device (.standard), like onboarding and Settings. Build 1.0 (11) read and saved it in the
    // account's own defaults here, so people who had already chosen were asked again; an answer
    // saved there is moved to the device on appear.
    @AppStorage(UserGender.storageKey, store: .standard) private var gender = ""
    @AppStorage(UserGender.storageKey) private var genderSavedInAccount = ""
    // Nujaima's notification explanation for Friends (Lamis/NotificationExplanation.swift).
    @State private var isExplainingFriendsNotifications = false
    // Joined through an invite: explain once the invite sheet has closed.
    @State private var askAfterInvite = false
    // Once, when the app first opens after onboarding (2026-12-18): Nujaima's explanation, so the daily
    // greetings can come even before any habit has a reminder. Offered only once per device.
    @AppStorage("notificationExplanationOfferedAtStart", store: .standard) private var offeredAtStart = false
    @State private var isExplainingAtStart = false

    var body: some View {
        ZStack {
            // Behind the pages while they cross, so nothing else shows through.
            AppTheme.background.ignoresSafeArea()

            page
                // Room under the last row of every scrolling page, so nothing stays behind
                // the floating tab bar. The bar's safe-area inset below doesn't reach inside a
                // NavigationStack (Home, My Habits, Friends, and Settings pushed from Home), so
                // the scroll content gets the same room as a content margin instead.
                .contentMargins(.bottom, tabBarClearance, for: .scrollContent)
                .id(selectedTab)
                .transition(TabSwitch.transition(arrival: drift.arrival, departure: drift.departure))
        }
        .onPreferenceChange(TabBarHiddenKey.self) { hidden in
            tabBarHidden = hidden
        }
        // The one tab bar for all tabs: it stays still while the pages switch.
        // Its inset keeps My Star's buttons (no NavigationStack there) above it.
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !tabBarHidden {
                BottomTabBar(selected: tabSelection)
                    .popoverTip(TabsTip(), arrowEdge: .bottom)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 8)
                    .environment(\.layoutDirection, appLayoutDirection)
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { tabBarHeight = $0 }
            }
        }
        // After a missed day: a small centered card over the page and the tab bar (Lamis/StreakCard.swift),
        // once per miss; Home's streak opens it again while the monthly restore can be used.
        .overlay {
            if store.missedSummary != nil || store.isStreakCardRequested {
                StreakCard(
                    canRestore: store.canRestoreStreak,
                    restoreDay: store.streakRestoreDay,
                    onContinue: { withAnimation(reduceMotion ? nil : .snappy) { store.continueAfterMiss() } },
                    onRestore: { withAnimation(reduceMotion ? nil : .snappy) { store.restoreStreak() } }
                )
                .transition(.opacity)
            }
        }
        .alert("مبروك!", isPresented: Binding(
            get: { store.justFinished != nil },
            set: { if !$0 { store.justFinished = nil } }
        ), presenting: store.justFinished) { _ in
            Button("شكراً") { }
        } message: { habit in
            // «٢١ يوم» with the right Arabic count (Lamis/DayCountText.swift).
            Text("كملت رحلة \(habit.name): \(dayCountText(habit.durationDays))!")
        }
        // A friend invite (link or code) opened before or after signing in. Shown once the device's
        // iCloud account is known (the app opens before that check ends; the invite needs it). While
        // iCloud can't tell, the invite waits for a later check instead of failing with "sign in to iCloud".
        .sheet(item: Binding(
            get: { journeyService.isCheckingAccount || journeyService.isAccountUnknown
                ? nil : inviteInbox.code.map(PendingInvite.init) },
            set: { if $0 == nil { inviteInbox.clear() } }
        ), onDismiss: {
            if askAfterInvite {
                askAfterInvite = false
                askForFriendsNotifications()
            }
        }) { pending in
            InviteAcceptView(code: pending.code, onJoined: { _ in
                askAfterInvite = true
                inviteInbox.clear()
                selectedTab = 3
            }, onClose: { inviteInbox.clear() })
        }
        .notificationExplanation(.friends, isPresented: $isExplainingFriendsNotifications)
        .notificationExplanation(.reminder, isPresented: $isExplainingAtStart) {
            // Allowed or not, the schedule (greetings included) is rebuilt with the answer.
            store.checkForNewDay()
        }
        .task {
            // Not over the ذكر / أنثى question, and only when iOS hasn't asked and "Not now" wasn't chosen.
            guard !offeredAtStart, !gender.isEmpty || UserGender(rawValue: genderSavedInAccount) != nil else { return }
            try? await Task.sleep(for: .seconds(1))
            let status = await NotificationExplanation.currentStatus()
            offeredAtStart = true
            if NotificationExplanation.shouldAsk(status: status, wantsNotifications: true,
                                                 declined: NotificationExplanation.declined) {
                isExplainingAtStart = true
            }
        }
        // Existing users from before the choice existed: asked once, without restarting onboarding
        // or touching any data; it closes as soon as they choose.
        .sheet(isPresented: Binding(get: { gender.isEmpty && UserGender(rawValue: genderSavedInAccount) == nil },
                                    set: { _ in })) {
            GenderPromptView()
        }
        .onAppear {
            if gender.isEmpty, UserGender(rawValue: genderSavedInAccount) != nil {
                gender = genderSavedInAccount
            }
        }
        .task { WahjTips.configure() }
        .environment(\.askForFriendsNotifications, askForFriendsNotifications)
        // Check for a new day / missed days whenever the app comes back to the front.
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                store.checkForNewDay()
                journeyService.syncStreaks()
            }
        }
        // If the app stays open past midnight, start the new day automatically.
        .task {
            while !Task.isCancelled {
                let calendar = Calendar.current
                guard let midnight = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: .now)) else { break }
                try? await Task.sleep(for: .seconds(midnight.timeIntervalSinceNow + 1))
                store.checkForNewDay()
            }
        }
    }

    // Starting or joining a journey: Nujaima explains notifications if iOS hasn't asked yet
    // and "Not now" wasn't chosen before.
    private func askForFriendsNotifications() {
        Task {
            let status = await NotificationExplanation.currentStatus()
            if NotificationExplanation.shouldAsk(status: status, wantsNotifications: true,
                                                 declined: NotificationExplanation.declined) {
                isExplainingFriendsNotifications = true
            }
        }
    }

    // The scroll room for the tab bar: its height plus a small gap, on the pages inside a
    // NavigationStack. Not on My Star, which gets the bar's inset directly, and none while
    // a pushed screen hides the bar.
    private var tabBarClearance: CGFloat {
        guard !tabBarHidden, selectedTab != 2 else { return 0 }
        return tabBarHeight + 12
    }

    @ViewBuilder private var page: some View {
        switch selectedTab {
        case 1:
            LamisView(selectedTab: $selectedTab)
        case 0:
            HomeView(selectedTab: $selectedTab)
        case 2:
            MySkyView(selectedTab: $selectedTab)
        default:
            FriendsTab(selectedTab: $selectedTab)
        }
    }

    // The tab bar's selection: sets the direction first, then switches on the next frame,
    // so the page that leaves already drifts the right way.
    private var tabSelection: Binding<Int> {
        Binding(
            get: { selectedTab },
            set: { newTab in
                guard newTab != selectedTab else { return }
                drift = TabSwitch.offsets(from: selectedTab, to: newTab,
                                          rightToLeft: appLayoutDirection == .rightToLeft,
                                          reduceMotion: reduceMotion)
                DispatchQueue.main.async {
                    withAnimation(TabSwitch.arrival) { selectedTab = newTab }
                }
            }
        )
    }
}

// Placeholder for tabs that teammates are building.
// The home placeholder has a settings button until Lujain's home page is connected.
struct ComingSoonView: View {
    var title: String
    @Binding var selectedTab: Int
    var showsSettings = false

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text(title)
                    .font(.largeTitle).bold()
                    .foregroundStyle(AppTheme.text)
                Spacer()
                Text("قريباً")
                    .font(.title2)
                    .foregroundStyle(Theme.text.opacity(0.7))
                Spacer()
                BottomTabBar(selected: $selectedTab)
            }
            Spacer()
            Text("قريباً")
                .font(.title2)
                .foregroundStyle(AppTheme.text.opacity(0.7))
            Spacer()
            BottomTabBar(selected: $selectedTab)
        }
        .environment(\.layoutDirection, appLayoutDirection)
    }
}

private struct PendingInvite: Identifiable {
    let code: String
    var id: String { code }
}

#Preview {
    RootView()
        .environment(HabitStore.preview)
        .environment(JourneyService())
        .environment(InviteInbox())
}
