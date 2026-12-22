import SwiftUI
import LinkPresentation

// صفحات الأصدقاء كلها هنا:
// الأصدقاء (زها) ← ابدأ عادة مع صديق ← اختيار العادة (زها) ← اختيار النجمة ← إرسال الدعوة
// وبعد ما تبدأ رحلة مشتركة: صفحة الرحلة (أعضاء، تقدم، ستريك، دعوة صديقة).
enum FriendsRoute: Hashable {
    case chooseHabit
    case chooseStar(habitID: UUID)
    // مدار الأصدقاء (Friends Orbit, 2026-12-23): a sky of only the shared-journey stars.
    case friendsOrbit
}

struct FriendsTab: View {
    @Binding var selectedTab: Int
    @Environment(JourneyService.self) private var service
    // Nujaima's notification explanation, when a journey is started (Lamis/NotificationExplanation.swift).
    @Environment(\.askForFriendsNotifications) private var askForFriendsNotifications

    // الصفحات المفتوحة
    @State private var path: [FriendsRoute] = []
    // الرحلة المعروضة لو عندك أكثر من رحلة
    @State private var selectedJourneyID: String?

    // The journey on screen. When it ends while open (the last friend left), it stays on screen as
    // a past journey: it used to vanish and the page silently switched to another journey (often one
    // still waiting for its first friend), so a friend leaving looked like an empty journey.
    @State private var shownJourneyID: String?

    private var currentState: JourneyState? {
        if let selectedJourneyID, let state = service.state(for: selectedJourneyID) { return state }
        return service.states.first
    }

    private var endedWhileOpen: JourneyState? {
        JourneyMenu.endedWhileOpen(shown: shownJourneyID, active: service.states, past: service.pastStates)
    }

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if let endedWhileOpen {
                    FriendsListView(
                        state: endedWhileOpen,
                        allStates: [],
                        selectedTab: $selectedTab,
                        isPast: true,
                        onClose: {
                            selectedJourneyID = nil
                            shownJourneyID = service.states.first?.id
                        }
                    )
                } else if let currentState {
                    FriendsListView(
                        state: currentState,
                        allStates: service.states,
                        selectedTab: $selectedTab,
                        onSelectJourney: { selectedJourneyID = $0; shownJourneyID = $0 },
                        onStartNew: { path.append(.chooseHabit) },
                        onOpenOrbit: { path.append(.friendsOrbit) }
                    )
                } else if (service.accountID != nil && !service.hasLoadedJourneys)
                            || (service.accountID == nil && (service.isCheckingAccount || service.isAccountUnknown)) {
                    // The first fetch of the journeys hasn't finished: a calm loading state instead
                    // of the "no journeys yet" introduction, which flashed before the journey appeared.
                    // iCloud couldn't tell the account yet: say Wahj is connecting (it checks again by itself).
                    ZStack {
                        SpaceBackground()
                        VStack(spacing: 12) {
                            ProgressView()
                                .tint(AppTheme.text)
                            if service.accountID == nil && service.isAccountUnknown {
                                Text("نحاول نتصل بـ iCloud")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(AppTheme.text)
                                Text("رحلاتك محفوظة، وبتظهر أول ما يرجع الاتصال")
                                    .font(.footnote)
                                    .foregroundStyle(AppTheme.textSecondary)
                                    .multilineTextAlignment(.center)
                            }
                        }
                        .padding(.horizontal, 32)
                    }
                } else {
                    // أول صفحة (زها): ما فيه رحلات مشتركة بعد
                    FriendsScreen(selectedTab: $selectedTab)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            // Remembers the journey on screen, except while an ended one is kept open.
            .onChange(of: currentState?.id, initial: true) { _, id in
                if endedWhileOpen == nil, let id { shownJourneyID = id }
            }
            .navigationDestination(for: FriendsRoute.self) { route in
                switch route {
                case .chooseHabit:
                    StartHabitTogetherScreen { habit in
                        path.append(.chooseStar(habitID: habit.id))
                    }
                    .hidesTabBar()   // pushed steps cover the tab bar (Lamis/RootView.swift), as before
                case .chooseStar(let habitID):
                    FriendChooseStarView(habitID: habitID) { journeyID in
                        // بعد الدعوة نرجع لأول صفحة وتظهر الرحلة
                        selectedJourneyID = journeyID
                        path = []
                        askForFriendsNotifications()
                    }
                    .hidesTabBar()
                case .friendsOrbit:
                    FriendsOrbitView { journeyID in
                        // "افتح الرحلة": the selected star hands off to the existing journey
                        // detail screen (FriendsListView) — same journey id, same navigation
                        // this tab already uses, never a reimplementation of it.
                        selectedJourneyID = journeyID
                        shownJourneyID = journeyID
                        path = []
                    }
                    .hidesTabBar()
                }
            }
        }
        .environment(\.layoutDirection, appLayoutDirection)
    }
}

// MARK: - Share sheet

// نافذة المشاركة الأصلية في iOS، وتقول لنا اذا انرسلت او لا.
// فيها «نسخ» تلقائيًا لنسخ الرابط والرمز.
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    let onDone: (Bool) -> Void

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let vc = UIActivityViewController(activityItems: items, applicationActivities: nil)
        // يشتغل بعد ما تخلص المشاركة
        vc.completionWithItemsHandler = { _, completed, _, _ in
            onDone(completed)
        }
        return vc
    }

    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}

// محتوى الدعوة: رسالة عربية فيها الرابط ورمز الدعوة، وصورة نُجيمة فوق النافذة.
// الرابط ما فيه أي بيانات شخصية، فقط رمز عشوائي.
final class InviteItem: NSObject, UIActivityItemSource {
    let text: String
    let url: URL

    init(text: String, url: URL) {
        self.text = text
        self.url = url
    }

    convenience init(invite: InviteSummary) {
        let star = StarProgress.names[min(max(invite.constellationIndex, 0), StarProgress.names.count - 1)]
        // The code and how to use it first (works even if the link doesn't open Wahj),
        // then the link (https: tappable in WhatsApp, opens Wahj directly).
        let text = String(localized: """
        تعال نكمل نجمة \(star) سوا في وهج
        عادتنا: \(invite.habitTitle)

        رمز الدعوة: \(InviteCode.formatted(invite.code))
        اضغط الرابط تحت، أو افتح وهج ← الأصدقاء ← عندك رمز دعوة؟ والصق الرمز.
        """)
        self.init(text: text, url: InviteCode.webLink(for: invite.code))
    }

    func activityViewControllerPlaceholderItem(_ vc: UIActivityViewController) -> Any {
        text
    }

    // اللي ينرسل فعليا
    func activityViewController(_ vc: UIActivityViewController,
                                itemForActivityType type: UIActivity.ActivityType?) -> Any? {
        "\(text)\n\(url.absoluteString)"
    }

    // العنوان والصورة فوق النافذة
    func activityViewControllerLinkMetadata(_ vc: UIActivityViewController) -> LPLinkMetadata? {
        let info = LPLinkMetadata()
        info.title = String(localized: "دعوة من وهج")
        info.originalURL = url
        // Wahj's app icon (InviteIcon is made from it), like other apps' share previews.
        if let image = UIImage(named: "InviteIcon") ?? UIImage(named: "starCharacter") {
            info.iconProvider = NSItemProvider(object: image)
        }
        return info
    }
}

#Preview {
    FriendsTab(selectedTab: .constant(3))
        .environment(HabitStore.preview)
        .environment(JourneyService())
}
