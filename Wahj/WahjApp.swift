import SwiftUI
import UIKit
import CloudKit
import GoogleSignIn

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions:
            [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        // Lets iCloud wake the app (silently) when friends' progress or encouragement changes.
        application.registerForRemoteNotifications()
        return true
    }

    // A silent iCloud push: fetch friends' changes (new encouragement shows a notification).
    // Only pushes from the Friends subscription: SwiftData's pushes for personal sync (any
    // change in the private database) are handled by SwiftData and need no Friends refresh.
    nonisolated func application(
        _ application: UIApplication,
        didReceiveRemoteNotification userInfo: [AnyHashable: Any]
    ) async -> UIBackgroundFetchResult {
        let subscriptionID = CKNotification(fromRemoteNotificationDictionary: userInfo)?.subscriptionID
        guard CloudThrottle.isFriendsPush(subscriptionID: subscriptionID) else { return .noData }
        return await Self.refreshFriends()
    }

    private static func refreshFriends() async -> UIBackgroundFetchResult {
        if let service = JourneyService.active {
            await service.refreshNow()
            return .newData
        }
        // Woken in the background before the app's screens started (so Friends isn't running
        // yet): check friends' news directly, so new encouragement shows now rather than the
        // next time the app is opened. Only for someone signed in to Wahj.
        guard await AppIdentity.signedInOwner() != nil,
              let iCloudName = await AppIdentity.iCloudRecordName() else { return .noData }
        // The service keeps its store weakly: hold this one until the refresh is done.
        let store = HabitStore()
        let service = JourneyService()
        service.activate(account: iCloudName, store: store)
        await service.refreshNow()
        service.activate(account: nil, store: store)
        return .newData
    }
}

@main
struct WahjApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self)
    var delegate

    // مصدر بيانات واحد للعادات تستخدمه كل الصفحات.
    @State private var habitStore = HabitStore()
    // الرحلات المشتركة مع الأصدقاء (iCloud) والدعوات اللي وصلت.
    @State private var journeyService = JourneyService()
    @State private var inviteInbox = InviteInbox()
    // فاتح / داكن / حسب الجهاز — من صفحة المظهر في البداية أو الإعدادات.
    @AppStorage("appearance") private var appearance = Appearance.dark
    // لغة وهج نفسها (عربي افتراضيًا، مستقلة عن لغة الجوال). من البداية أو الإعدادات.
    @AppStorage(AppLanguage.storageKey) private var language = AppLanguage.arabic
    // لون وهج: بنفسجي (الأصلي) أو كحلي. من البداية أو الإعدادات.
    @AppStorage(ColorTheme.storageKey) private var colorTheme = ColorTheme.purple

    init() {
        AppLanguage.current.activate()
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                // تغيير اللغة يحدّث التطبيق كله: النصوص والاتجاه (يمين/يسار). The screens
                // are redrawn in the new language with a soft cross-fade; the open tab and
                // Settings are kept (SceneStorage), and the user's data isn't touched.
                ContentView()
                    .environment(\.locale, language.locale)
                    .environment(\.layoutDirection, language.layoutDirection)
                    // The color theme too (only Purple since Phase 4): some views (backgrounds
                    // drawn with shapes or Canvas) don't always re-read colors in place.
                    // Redrawing every screen with a soft cross-fade is reliable; the open tab
                    // and Settings are kept (SceneStorage) and the user's data isn't touched.
                    .id("\(language.rawValue)-\(colorTheme.rawValue)")
                    .transition(.opacity)
            }
            .animation(.easeInOut(duration: 0.3), value: language)
            .animation(.easeInOut(duration: 0.35), value: colorTheme)
            // The theme trait (Lamis/ColorThemeTrait.swift) for views that resolve colors in place.
            .environment(\.wahjColorTheme, colorTheme)
                .environment(habitStore)
                .environment(journeyService)
                .environment(inviteInbox)
                .preferredColorScheme(appearance.colorScheme)
                .onChange(of: language) { _, newValue in
                    newValue.activate()
                }
                // Chosen on this device just now: the synced profile mustn't put the old value back.
                // (A value the synced profile itself just put here isn't a choice: PersonalStore.)
                .onChange(of: colorTheme) { _, newValue in
                    PersonalStore.recordDeviceChoice(ColorTheme.storageKey, value: newValue.rawValue)
                }
                .onChange(of: appearance) { _, newValue in
                    PersonalStore.recordDeviceChoice("appearance", value: newValue.rawValue)
                }
                // wahj://invite/CODE (والروابط القديمة https://wahj-ad44b.web.app/i/CODE)
                // تنحفظ الدعوة وتفتح بعد تسجيل الدخول والتهيئة. رابط عودة تسجيل الدخول بـ
                // Google يُفحص أولًا؛ أي رابط ثاني يكمل لفحص الدعوة كالمعتاد.
                .onOpenURL { url in
                    if GIDSignIn.sharedInstance.handle(url) { return }
                    if let code = InviteCode.from(url: url) { inviteInbox.receive(code) }
                }
                .onContinueUserActivity(NSUserActivityTypeBrowsingWeb) { activity in
                    if let url = activity.webpageURL, let code = InviteCode.from(url: url) {
                        inviteInbox.receive(code)
                    }
                }
        }
    }
}
