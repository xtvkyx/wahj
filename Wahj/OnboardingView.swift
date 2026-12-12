//
//  OnboardingView.swift
//  Wahj
//
//  Created by ghala alshreef on 05/06/1448 AH.
//

import SwiftUI

private enum IntroColors {
    static var text: Color { AppTheme.text }
    static var secondary: Color { AppTheme.textSecondary }
    static var pink: Color { AppTheme.accent }
    static var card: Color { AppTheme.field }
    static var purple: Color { AppTheme.elevated }
    static var darkCard: Color { AppTheme.surface }
    static var background: Color { AppTheme.background }
}

private enum IntroAppearance: String, CaseIterable, Identifiable {
    case system, light, dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return String(localized: "حسب الجهاز")
        case .light: return String(localized: "فاتح")
        case .dark: return String(localized: "داكن")
        }
    }

    var subtitle: String {
        switch self {
        case .system: return String(localized: "يتبع جوالك")
        case .light: return String(localized: "نهاري")
        case .dark: return String(localized: "ليلي")
        }
    }
}

struct OnboardingView: View {
    // نفس اختيار المظهر في الإعدادات، ويتطبق على التطبيق كله فورًا.
    @AppStorage("appearance", store: .standard)
    private var appearance = "dark"

    @AppStorage("displayName")
    private var savedName = ""
    // ذكر / أنثى (Lamis/UserGender.swift): the first page now (2026-12-12); appearance moved to Settings.
    @AppStorage(UserGender.storageKey, store: .standard)
    private var gender = ""

    @State private var name = ""
    @State private var showNamePage = false
    @State private var showWelcome = false

    @FocusState private var nameFocused: Bool

    private var cleanName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        ZStack {
            SpaceBackground()
                .environment(\.meteorLane, showNamePage ? nil : .onboardingLook)

            VStack(spacing: 0) {
                ScrollView {
                    // The two pages cross-fade (see withAnimation below) instead of jumping.
                    if showNamePage {
                        namePage
                            .transition(.opacity)
                    } else {
                        genderPage
                            .transition(.opacity)
                    }
                }
                .scrollDismissesKeyboard(.interactively)
                // The name page's way back to the look page, over the corner (the page doesn't move).
                .overlay(alignment: .topLeading) {
                    if showNamePage { backButton }
                }

                footer
                    .padding(.top, 20)
            }
            .padding(.horizontal, 28)
            .padding(.top, 20)
            .padding(.bottom, 55)
        }
        .foregroundStyle(IntroColors.text)
        .environment(\.layoutDirection, appLayoutDirection)
        .fullScreenCover(isPresented: $showWelcome) {
            WelcomeView()
        }
        .onAppear {
            name = savedName
        }
    }

    // Back to the look page, like Add Habit's back button: on the right pointing right in
    // Arabic, on the left pointing left in English (chevron.backward follows the layout direction).
    private var backButton: some View {
        Button {
            nameFocused = false
            withAnimation(.easeInOut(duration: 0.2)) {
                showNamePage = false   // the typed name stays in `name`
            }
        } label: {
            Image(systemName: "chevron.backward")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(IntroColors.pink)
                .frame(width: 44, height: 44)
                .background(WahjGlass(shape: Circle()))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("رجوع")
    }

    // MARK: - ذكر أو أنثى (first page)

    // How Nujaima addresses the person in Arabic. Replaced the appearance choice on 2026-12-12
    // (Light / Dark / Match device are in Settings → Look, unchanged).
    private var genderPage: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("قبل ما نبدأ")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(IntroColors.secondary)

            Text("كيف نخاطبك؟")
                .font(.title.bold())

            Text("عشان نجيمة تكلمك بالصيغة الصح")
                .font(.subheadline)
                .foregroundStyle(IntroColors.secondary)
                .fixedSize(horizontal: false, vertical: true)

            GenderChoice(selection: $gender, height: 72)
                .padding(.top, 28)

            Text("تغييره متاح من الإعدادات متى ما احتجت")
                .font(.footnote)
                .foregroundStyle(IntroColors.secondary)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
                .padding(.top, 14)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 24)
    }

    // MARK: - اختيار المظهر (no longer shown in onboarding; kept for reference)

    private var appearancePage: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("قبل ما نبدأ")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(IntroColors.secondary)

            // Phase 4: with the Navy theme removed, this page is back to its own original
            // light / dark choice (as in the first App Store version, f26b5cb), without the
            // color-theme row.
            Text("وش يريح عينك؟")
                .font(.title.bold())

            HStack(alignment: .top, spacing: 14) {
                ForEach(IntroAppearance.allCases) { option in
                    appearanceOption(option)
                }
            }
            .padding(.top, 28)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 24)
    }

    private func appearanceOption(
        _ option: IntroAppearance
    ) -> some View {
        Button {
            appearance = option.rawValue
        } label: {
            VStack(spacing: 10) {
                ZStack(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(cardColor(option))

                    VStack(alignment: .trailing, spacing: 12) {
                        Capsule()
                            .fill(detailColor(option))
                            .frame(width: 44, height: 6)

                        RoundedRectangle(cornerRadius: 12)
                            .fill(
                                option == .light
                                ? detailColor(option)
                                : IntroColors.purple
                            )
                            .frame(height: 60)

                        if option == .system {
                            ForEach(0..<3) { _ in
                                Capsule()
                                    .fill(IntroColors.darkCard)
                                    .frame(height: 14)
                            }
                        }

                        Spacer(minLength: 0)
                    }
                    .padding(10)

                    if appearance == option.rawValue {
                        Image(systemName: "checkmark")
                            .font(.caption.bold())
                            .foregroundStyle(AppTheme.text)
                            .frame(width: 22, height: 22)
                            .background(
                                IntroColors.pink,
                                in: Circle()
                            )
                            .padding(8)
                    }
                }
                .frame(height: 190)

                Text(option.title)
                    .font(.subheadline.bold())
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                Text(option.subtitle)
                    .font(.caption)
            }
            .foregroundStyle(IntroColors.secondary)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(option.title)
        .accessibilityAddTraits(
            appearance == option.rawValue ? [.isSelected] : []
        )
    }

    private func cardColor(_ option: IntroAppearance) -> Color {
        switch option {
        case .system:
            return IntroColors.purple
        case .light:
            return Color(red: 0.69, green: 0.66, blue: 0.72)
        case .dark:
            return IntroColors.darkCard
        }
    }

    private func detailColor(_ option: IntroAppearance) -> Color {
        option == .light
        ? Color(red: 0.64, green: 0.60, blue: 0.69)
        : IntroColors.darkCard
    }

    // MARK: - إدخال الاسم

    private var namePage: some View {
        VStack(spacing: 14) {
            // Sleeping Najima inside her orbit, moving along it like everywhere else (Phase 4).
            StarOrbit {
                Image("starSleeping")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 233, height: 233)
            }
            .scaleEffect(0.75)
            .frame(height: 235)
            .accessibilityHidden(true)

            Text(byGender(male: String(localized: "وش حاب نناديك؟"), female: String(localized: "وش حابة نناديك؟")))
                .font(.title.bold())
                .multilineTextAlignment(.center)

            Text("نُجيمة بتناديك باسمك داخل التطبيق")
                .font(.subheadline)
                .foregroundStyle(IntroColors.secondary)
                .multilineTextAlignment(.center)

            VStack(alignment: .leading, spacing: 10) {
                Text("اسمك")
                    .font(.subheadline.weight(.semibold))

                TextField(byGender(male: String(localized: "اكتب اسمك"), female: String(localized: "اكتبي اسمك")), text: $name)
                    .font(.body)
                    .foregroundStyle(IntroColors.secondary)
                    // Follows the language: right in Arabic, left in English.
                    .multilineTextAlignment(.leading)
                    .textContentType(.givenName)
                    .submitLabel(.done)
                    .focused($nameFocused)
                    .onSubmit {
                        nameFocused = false
                    }
                    .padding(.horizontal, 20)
                    .frame(height: 56)
                    .background(
                        IntroColors.card,
                        in: RoundedRectangle(cornerRadius: 18)
                    )
                    .tint(IntroColors.pink)
            }
            .padding(.top, 28)
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, 24)
    }

    // MARK: - زر المتابعة

    private var footer: some View {
        VStack(spacing: 16) {
            // (The device/light/dark note is gone: onboarding now only picks the color theme.)

            Button {
                if showNamePage {
                    nameFocused = false
                    savedName = cleanName
                    showWelcome = true                } else {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showNamePage = true
                    }
                }
            } label: {
                Text("متابعة")
                    .font(.headline)
                    .foregroundStyle(IntroColors.background)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(IntroColors.pink, in: Capsule())
                    // الظل تحت الزر فقط، مو على النص
                    .compositingGroup()
                    .shadow(
                        color: AppTheme.accentShadow,
                        radius: 0,
                        y: 5
                    )
            }
            .buttonStyle(.plain)
            // The first page needs ذكر or أنثى; the name page needs a name.
            .disabled(showNamePage ? cleanName.isEmpty : gender.isEmpty)
            .opacity(
                (showNamePage ? cleanName.isEmpty : gender.isEmpty) ? 0.5 : 1
            )
        }
    }
}

#Preview {
    OnboardingView()
}
