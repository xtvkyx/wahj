import SwiftUI

// Settings (Phase 3, Stage D): four sections, each with a one-line explanation: Look (color
// theme and light/dark, unchanged), Account, Notifications and language, About Wahj (replay the
// original intro, contact, terms, version).
struct SettingsView: View {
    // Device-level (not per account), the same key the app and onboarding use.
    @AppStorage("appearance", store: .standard) private var appearance = Appearance.dark
    @Environment(\.openURL) private var openURL
    @Environment(\.dismiss) private var dismiss
    // Device-level like the appearance: which language Wahj uses.
    @AppStorage(AppLanguage.storageKey, store: .standard) private var language = AppLanguage.arabic

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    // «الإشعارات» before iOS has asked: Nujaima's explanation (an explicit request, so it shows
    // even after an earlier "Not now"); after that, the iPhone's notification settings.
    @State private var isExplainingNotifications = false
    // «شوف التعريف مرة ثانية»: the original intro (Wahj/WelcomeView.swift: Najima's welcome and
    // how stars work), replayed for any user; nothing is reset or saved.
    @State private var isReplayingIntro = false
    // ذكر / أنثى (Lamis/UserGender.swift), changeable here at any time.
    @AppStorage(UserGender.storageKey, store: .standard) private var gender = ""

    // Contact Us opens the mail composer: the same subject for everyone, and a short editable start.
    private static let supportAddress = "wahj.support@gmail.com"
    private static let supportSubject = "وهج | Wahj"
    @State private var mailUnavailable = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header

                // Look: light or dark (the Navy color theme was removed in Phase 4).
                section(title: String(localized: "الشكل"), note: String(localized: "فاتح أو داكن، أو حسب جوالك")) {
                    HStack(spacing: 10) {
                        // Match device, Light or Dark (Wahj starts in Dark). The onboarding's own
                        // appearance page was replaced by ذكر / أنثى on 2026-12-12, so all three live here.
                        ForEach([Appearance.system, Appearance.light, Appearance.dark], id: \.self) { option in
                            AppearanceCard(option: option, isSelected: appearance == option) {
                                appearance = option
                            }
                        }
                    }
                }

                // Account (Ghala): who is signed in, and sign out
                section(title: String(localized: "الحساب"), note: String(localized: "اسمك وطريقة مخاطبتك وتسجيل الدخول وحذف الحساب")) {
                    VStack(alignment: .leading, spacing: 14) {
                        // How Nujaima addresses you in Arabic (ذكر / أنثى).
                        VStack(alignment: .leading, spacing: 8) {
                            Text("المخاطبة")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Theme.text)
                            GenderChoice(selection: $gender, height: 46)
                        }
                        AccountSection()
                    }
                }

                section(title: String(localized: "التنبيهات واللغة"), note: String(localized: "تذكيرات نجيمة ولغة التطبيق")) {
                    VStack(spacing: 0) {
                        Button {
                            openNotifications()
                        } label: {
                            row(icon: "bell", title: String(localized: "الإشعارات")) { chevron }
                        }
                        .buttonStyle(.plain)

                        Divider().overlay(Theme.border)

                        // اللغة: يفتح صفحة اللغة حقت وهج (مو إعدادات الآيفون)
                        NavigationLink {
                            LanguageSelectionView()
                        } label: {
                            row(icon: "globe", title: String(localized: "اللغة")) {
                                HStack(spacing: 6) {
                                    Text(language.nativeName)
                                        .font(.subheadline)
                                        .foregroundStyle(Theme.text.opacity(0.6))
                                    chevron
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }

                section(title: String(localized: "عن وهج"), note: String(localized: "تعريف التطبيق والتواصل معنا")) {
                    VStack(spacing: 0) {
                        Button { isReplayingIntro = true } label: {
                            row(icon: "sparkles", title: byGender(male: String(localized: "شوف التعريف مرة ثانية"), female: String(localized: "شوفي التعريف مرة ثانية"))) { chevron }
                        }
                        .buttonStyle(.plain)

                        Divider().overlay(Theme.border)

                        Button(action: contactUs) {
                            row(icon: "envelope", title: String(localized: "تواصل معنا")) { chevron }
                        }
                        .buttonStyle(.plain)

                        Divider().overlay(Theme.border)

                        // Both pages are inside Wahj (Lamis/LegalPages.swift), in the app's language.
                        NavigationLink {
                            LegalPageView(document: .privacy)
                        } label: {
                            row(icon: "hand.raised", title: String(localized: "سياسة الخصوصية")) { chevron }
                        }
                        .buttonStyle(.plain)

                        Divider().overlay(Theme.border)

                        NavigationLink {
                            LegalPageView(document: .terms)
                        } label: {
                            row(icon: "doc.text", title: String(localized: "شروط الاستخدام")) { chevron }
                        }
                        .buttonStyle(.plain)

                        Divider().overlay(Theme.border)

                        row(icon: "info.circle", title: String(localized: "عن وهج")) {
                            Text("الإصدار \(appVersion)")
                                .font(.subheadline)
                                .foregroundStyle(Theme.text.opacity(0.6))
                        }
                    }
                }
            }
            .padding()
        }
        .scrollIndicators(.hidden)
        .background { StarryBackground() }
        .toolbar(.hidden, for: .navigationBar)
        .environment(\.layoutDirection, appLayoutDirection)
        .animation(.snappy, value: appearance)
        .notificationExplanation(.reminder, isPresented: $isExplainingNotifications)
        .alert("ما قدرنا نفتح البريد", isPresented: $mailUnavailable) {
            Button("نسخ البريد") { UIPasteboard.general.string = Self.supportAddress }
            Button("تمام", role: .cancel) {}
        } message: {
            Text("ما فيه تطبيق بريد جاهز على هذا الجوال، بس نقدر ننسخ لك عنوان بريدنا.")
        }
        .fullScreenCover(isPresented: $isReplayingIntro) {
            WelcomeView { isReplayingIntro = false }
                .withoutTabBarRoom()
        }
    }

    // Opens a new email to the team. Without a mail app set up, a short message offers to copy
    // the address instead (the row itself doesn't show it).
    private func contactUs() {
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = Self.supportAddress
        components.queryItems = [
            URLQueryItem(name: "subject", value: Self.supportSubject),
            URLQueryItem(name: "body", value: String(localized: "هلا فريق وهج،\n\nعندي اقتراح أو ملاحظة أو سؤال:\n\n"))
        ]
        guard let url = components.url else { mailUnavailable = true; return }
        openURL(url) { accepted in
            if !accepted { mailUnavailable = true }
        }
    }

    private func openNotifications() {
        Task {
            let status = await NotificationExplanation.currentStatus()
            if NotificationExplanation.shouldAsk(status: status, wantsNotifications: true,
                                                 declined: NotificationExplanation.declined, explicit: true) {
                isExplainingNotifications = true
            } else if let url = URL(string: UIApplication.openNotificationSettingsURLString) {
                openURL(url)
            }
        }
    }

    private var chevron: some View {
        Image(systemName: "chevron.forward")
            .font(.footnote.bold())
            .foregroundStyle(Theme.text.opacity(0.4))
    }

    private var header: some View {
        HStack(spacing: 12) {
            // Wahj's own back button (like My Sky's): the system one kept the Arabic arrow
            // direction in English and floated over the rows when scrolling.
            Button { dismiss() } label: {
                Image(systemName: "chevron.backward")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(AppTheme.accent)
                    .frame(width: 44, height: 44)
                    .background(WahjGlass(shape: Circle()))
            }
            .accessibilityLabel(String(localized: "رجوع"))
            Text("الإعدادات")
                .font(.largeTitle).bold()
                .foregroundStyle(Theme.text)
            Spacer()
            Image("app icon?")
                .resizable()
                .scaledToFit()
                .frame(width: 64, height: 64)
                .accessibilityHidden(true)
        }
    }

    // A titled group inside a rounded card.
    private func section<Content: View>(title: String, note: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(Theme.text)
                Text(note)
                    .font(.footnote)
                    .foregroundStyle(Theme.text.opacity(0.6))
            }
            content()
                .padding(14)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: 24))
                .overlay(RoundedRectangle(cornerRadius: 24).stroke(Theme.border, lineWidth: 1))
        }
    }

    private func row<Trailing: View>(icon: String, title: String, @ViewBuilder trailing: () -> Trailing) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.body)
                .foregroundStyle(Theme.pink)
                .frame(width: 32, height: 32)
                .background(Theme.pink.opacity(0.15), in: RoundedRectangle(cornerRadius: 10))
            Text(title)
                .font(.body)
                .foregroundStyle(Theme.text)
            Spacer()
            trailing()
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }
}

// One appearance choice: a small phone with a mini habit card, a title and a subtitle.
// Wahj's language page (opened from Settings): the same cards, colors and
// starry background as Settings. Choosing a language updates the app right away.
struct LanguageSelectionView: View {
    @AppStorage(AppLanguage.storageKey, store: .standard) private var language = AppLanguage.arabic
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // The same back button as Settings (the arrow follows the app's language).
                HStack(spacing: 12) {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.backward")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(AppTheme.accent)
                            .frame(width: 44, height: 44)
                            .background(WahjGlass(shape: Circle()))
                    }
                    .accessibilityLabel(String(localized: "رجوع"))
                    Text("اللغة")
                        .font(.largeTitle).bold()
                        .foregroundStyle(Theme.text)
                }

                VStack(spacing: 0) {
                    ForEach(AppLanguage.allCases) { option in
                        Button {
                            guard option != language else { return }
                            AppLanguage.select(option)
                        } label: {
                            HStack(spacing: 12) {
                                Text(option.nativeName)
                                    .font(.body.weight(.semibold))
                                    .foregroundStyle(Theme.text)
                                Spacer()
                                Image(systemName: language == option ? "checkmark.circle.fill" : "circle")
                                    .font(.title3)
                                    .foregroundStyle(language == option ? Theme.pink : Theme.border)
                            }
                            .padding(.vertical, 14)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(language == option ? .isSelected : [])

                        if option != AppLanguage.allCases.last {
                            Divider().overlay(Theme.border)
                        }
                    }
                }
                .padding(.horizontal, 14)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: 24))
                .overlay(RoundedRectangle(cornerRadius: 24).stroke(Theme.border, lineWidth: 1))
            }
            .padding()
        }
        .scrollIndicators(.hidden)
        .background { StarryBackground() }
        .toolbar(.hidden, for: .navigationBar)
        .environment(\.layoutDirection, appLayoutDirection)
    }
}

private struct AppearanceCard: View {
    let option: Appearance
    let isSelected: Bool
    let action: () -> Void

    private var subtitle: String { option.subtitle }

    // The drawing always shows the mode it stands for (not the current mode).
    private let darkPalette = PreviewPalette.dark
    private let lightPalette = PreviewPalette.light

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                phoneDrawing
                    .frame(height: 120)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(isSelected ? Theme.pink : Theme.border, lineWidth: isSelected ? 2.5 : 1)
                    )
                    .overlay(alignment: .topLeading) {
                        if isSelected {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.title3)
                                .foregroundStyle(Theme.onAccent, Theme.pink)
                                .padding(6)
                        }
                    }
                    .scaleEffect(isSelected ? 1 : 0.96)

                Text(option.title)
                    .font(.subheadline.bold())
                    .foregroundStyle(Theme.text)
                Text(subtitle)
                    .font(.caption2)
                    .foregroundStyle(Theme.text.opacity(0.6))
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(option.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    @ViewBuilder
    private var phoneDrawing: some View {
        switch option {
        case .dark:
            miniScreen(darkPalette, icon: "moon.fill")
        case .light:
            miniScreen(lightPalette, icon: "sun.max.fill")
        case .system:
            // Half light, half dark.
            HStack(spacing: 0) {
                miniScreen(lightPalette, icon: "sun.max.fill")
                miniScreen(darkPalette, icon: "moon.fill")
            }
        }
    }

    private func miniScreen(_ p: PreviewPalette, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(p.accent)
            // Two tiny habit cards
            ForEach(0..<2, id: \.self) { _ in
                HStack(spacing: 4) {
                    Circle().stroke(p.accent, lineWidth: 1.5).frame(width: 10, height: 10)
                    Capsule().fill(p.line).frame(height: 5)
                }
                .padding(5)
                .background(p.card, in: RoundedRectangle(cornerRadius: 6))
            }
            Spacer(minLength: 0)
        }
        .padding(8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(p.screen)
    }
}

// The colors drawn in the small phone previews (Wahj's Purple, dark and light).
private struct PreviewPalette {
    let screen, card, line, accent: Color

    // Khuzama accents (Phase 4), matching the colour sets.
    static let dark = PreviewPalette(screen: Color(hex: "33203F"), card: Color(hex: "4B2F5C"),
                                     line: Color(hex: "6A4A7C"), accent: Color(hex: "C6A7E6"))
    static let light = PreviewPalette(screen: Color(hex: "F7F1FB"), card: Color(hex: "EFE6F7"),
                                      line: Color(hex: "D6C6E6"), accent: Color(hex: "744793"))
}

// The onboarding choice between Wahj's dark and light look: a tall miniature Wahj screen in
// that look, a title and a subtitle. (It replaced the Purple / Navy theme cards in Phase 4.)
struct AppearancePreviewCard: View {
    let option: Appearance
    let isSelected: Bool
    var previewHeight: CGFloat = 132
    let action: () -> Void

    private var palette: PreviewPalette { option == .light ? .light : .dark }
    private let sky = Color(hex: "6E3F8A")

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                ThemeScreenPreview(palette: palette, sky: sky)
                    .frame(height: previewHeight)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(isSelected ? palette.accent : Theme.border.opacity(0.7),
                                    lineWidth: isSelected ? 2.5 : 1)
                    }
                    // A small, quiet check in the corner of the chosen theme.
                    .overlay(alignment: .topTrailing) {
                        if isSelected {
                            Image(systemName: "checkmark")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(palette.screen)
                                .frame(width: 24, height: 24)
                                .background(palette.accent, in: Circle())
                                .padding(10)
                                .transition(.scale.combined(with: .opacity))
                        }
                    }
                    .shadow(color: isSelected ? palette.accent.opacity(0.28) : .clear, radius: 14, y: 6)
                    .scaleEffect(isSelected ? 1 : 0.96)

                VStack(spacing: 3) {
                    Text(option.title)
                        .font(.headline)
                        .foregroundStyle(Theme.text)
                    Text(option.subtitle)
                        .font(.caption)
                        .foregroundStyle(Theme.text.opacity(0.6))
                }
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
            .animation(.snappy(duration: 0.25), value: isSelected)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(option.title)
        .accessibilityHint(option.subtitle)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// A miniature Wahj screen in a theme's own colors (background, header, sky card, habit rows
// and the accent button), so each choice shows the whole look rather than a color swatch.
private struct ThemeScreenPreview: View {
    let palette: PreviewPalette
    let sky: Color

    var body: some View {
        GeometryReader { geo in
            let unit = geo.size.height / 100
            VStack(alignment: .leading, spacing: unit * 4) {
                // Header: title line and a small round button
                HStack {
                    Capsule().fill(palette.line).frame(width: geo.size.width * 0.38, height: unit * 3.2)
                    Spacer()
                    Circle().fill(palette.card).frame(width: unit * 6, height: unit * 6)
                }
                .padding(.top, unit * 2)

                // The large sky card
                RoundedRectangle(cornerRadius: unit * 4, style: .continuous)
                    .fill(sky)
                    .frame(height: unit * 30)

                // Two habit rows: the accent ring and the habit's line
                ForEach(0..<2, id: \.self) { row in
                    HStack(spacing: unit * 3) {
                        Circle()
                            .stroke(palette.accent, lineWidth: max(1.5, unit * 0.8))
                            .frame(width: unit * 7, height: unit * 7)
                        Capsule().fill(palette.line)
                            .frame(width: geo.size.width * (row == 0 ? 0.42 : 0.3), height: unit * 2.4)
                        Spacer(minLength: 0)
                    }
                    .padding(unit * 2.5)
                    .background(palette.card, in: RoundedRectangle(cornerRadius: unit * 3.5, style: .continuous))
                }

                Spacer(minLength: 0)

                // The accent button
                Capsule().fill(palette.accent).frame(height: unit * 8)
            }
            .padding(unit * 5)
            .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
            .background(palette.screen)
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
