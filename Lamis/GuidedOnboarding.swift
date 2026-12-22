//
//  GuidedOnboarding.swift
//  Wahj
//
//  Phase 3, Stage B: the guided first-time experience (replaces OnboardingView + WelcomeView in
//  SignedInRootView; those files stay unused, unchanged). One sequence with a constellation
//  progress indicator (Lamis/OnboardingProgress.swift):
//    1. welcome (Nujaima, Wahj's purpose)   2. look (dark or light)   3. name
//    4. light your first star (interactive)  5. choose your star (Wahj/StarSelectionView.swift)
//  then the first habit (Add Habit, with suggestions). Saving it ends onboarding.
//  Replay mode (Stage C, from Settings) shows steps 1 and 4 only and changes nothing.
//

import SwiftUI

enum OnboardingStep: Equatable {
    case welcome, theme, name, firstStar
}

enum OnboardingMode {
    case firstRun   // a new account
    case replay     // "see the intro again" from Settings

    var steps: [OnboardingStep] {
        switch self {
        case .firstRun: [.welcome, .theme, .name, .firstStar]
        case .replay: [.welcome, .firstStar]
        }
    }

    // First run ends on the star screen, which is one more step of the progress indicator.
    var totalSteps: Int {
        self == .firstRun ? steps.count + 1 : steps.count
    }
}

struct GuidedOnboardingView: View {
    var mode: OnboardingMode = .firstRun
    var onFinishReplay: () -> Void = {}

    // Dark or light, the same setting as Settings; applied to the whole app right away.
    // (Before Phase 4 this step chose Purple or Navy; Navy was removed.)
    @AppStorage("appearance", store: .standard) private var appearance = Appearance.dark
    @AppStorage("displayName") private var savedName = ""
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var index = 0
    @State private var name = ""
    @State private var litFirstStar = false
    @State private var showStarSelection = false
    @FocusState private var nameFocused: Bool

    private var steps: [OnboardingStep] { mode.steps }
    private var step: OnboardingStep { steps[index] }
    private var isLastStep: Bool { index == steps.count - 1 }
    private var cleanName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    private var canContinue: Bool {
        switch step {
        case .name: !cleanName.isEmpty
        case .firstStar: litFirstStar
        default: true
        }
    }

    var body: some View {
        ZStack {
            SpaceBackground()

            VStack(spacing: 0) {
                header

                ScrollView {
                    content
                        .id(index)
                        .transition(.opacity)
                }
                .scrollIndicators(.hidden)
                .scrollDismissesKeyboard(.interactively)
                // The chosen look's glow reaches past the content edge without being cut.
                .scrollClipDisabled()

                OnboardingProgress(current: index, total: mode.totalSteps)
                    .padding(.vertical, 14)

                continueButton
            }
            .padding(.horizontal, 28)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .foregroundStyle(AppTheme.text)
        .environment(\.layoutDirection, appLayoutDirection)
        // Replayed from Settings it opens over a tab page: no tab bar room here.
        .withoutTabBarRoom()
        .sensoryFeedback(.selection, trigger: index)
        .fullScreenCover(isPresented: $showStarSelection) {
            StarSelectionView(progressStep: (index: mode.totalSteps - 1, total: mode.totalSteps))
        }
        .onAppear { name = savedName }
    }

    // MARK: - Header and continue

    private var header: some View {
        HStack {
            if index > 0 {
                Button {
                    nameFocused = false
                    withAnimation(.easeInOut(duration: 0.2)) { index -= 1 }
                } label: {
                    Image(systemName: "chevron.backward")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(AppTheme.accent)
                        .frame(width: 44, height: 44)
                        .background(WahjGlass(shape: Circle()))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("رجوع")
            } else if mode == .replay {
                Button { onFinishReplay() } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(AppTheme.accent)
                        .frame(width: 44, height: 44)
                        .background(WahjGlass(shape: Circle()))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("إغلاق")
            }
            Spacer()
        }
        .frame(height: 44)
    }

    private var continueTitle: String {
        if step == .welcome { return String(localized: "يلا نبدأ") }
        if isLastStep && mode == .replay { return String(localized: "تم") }
        return String(localized: "متابعة")
    }

    private var continueButton: some View {
        Button(action: advance) {
            Text(continueTitle)
                .font(.headline)
                .foregroundStyle(AppTheme.background)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(AppTheme.accent, in: Capsule())
                .compositingGroup()
                .shadow(color: AppTheme.accentShadow, radius: 0, y: 5)
        }
        .buttonStyle(.plain)
        .disabled(!canContinue)
        .opacity(canContinue ? 1 : 0.5)
    }

    private func advance() {
        if step == .name {
            nameFocused = false
            savedName = cleanName
        }
        if isLastStep {
            switch mode {
            case .firstRun: showStarSelection = true
            case .replay: onFinishReplay()
            }
        } else {
            withAnimation(.easeInOut(duration: 0.2)) { index += 1 }
        }
    }

    // MARK: - Steps

    @ViewBuilder private var content: some View {
        switch step {
        case .welcome: welcomeStep
        case .theme: themeStep
        case .name: nameStep
        case .firstStar: firstStarStep
        }
    }

    // 1. Nujaima introduces Wahj (the same texts as the earlier welcome page).
    private var welcomeStep: some View {
        VStack(spacing: 24) {
            VStack(alignment: .leading, spacing: 8) {
                Text("هلا! أنا نُجيمة").font(.headline)
                Text("بساعدك على عاداتك كل يوم").font(.subheadline)
            }
            .foregroundStyle(AppTheme.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(22)
            .background(AppTheme.field, in: RoundedRectangle(cornerRadius: 26))

            StarOrbit {
                AnimatedStar(imageName: "starWink", size: 190)
            }
            .frame(height: 280)
            .accessibilityLabel("نُجيمة")

            VStack(spacing: 12) {
                Text(savedName.isEmpty ? String(localized: "أهلًا فيك في وهج") : String(localized: "أهلًا \(savedName) في وهج"))
                    .font(.title.bold())
                Text("كل يوم التزام يقرّبك من نجمتك")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
            }
            .multilineTextAlignment(.center)
        }
        .padding(.top, 8)
    }

    // 2. The look: Wahj dark (the night sky, the default) or light.
    private var themeStep: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("قبل ما نبدأ")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppTheme.textSecondary)
            Text("اختار شكل وهج")
                .font(.title.bold())
            Text("داكن مثل سماء الليل، أو فاتح للنهار.")
                .font(.subheadline)
                .foregroundStyle(AppTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 16) {
                ForEach([Appearance.dark, Appearance.light], id: \.self) { option in
                    AppearancePreviewCard(option: option, isSelected: appearance == option, previewHeight: 270) {
                        appearance = option
                    }
                }
            }
            .padding(.top, 22)
            Text(byGender(male: "تقدر تغيره من الإعدادات متى ما بغيت.",
                          female: "تقدرين تغيرينه من الإعدادات متى ما بغيتي."))
                .font(.footnote)
                .foregroundStyle(AppTheme.textSecondary)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
                .padding(.top, 14)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // 3. The name (same texts as before).
    private var nameStep: some View {
        VStack(spacing: 14) {
            // Sleeping Najima inside her orbit, moving along it like everywhere else (175 pt on screen).
            StarOrbit {
                Image("starSleeping")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 233, height: 233)
            }
            .scaleEffect(0.75)
            .frame(height: 235)
            .accessibilityHidden(true)

            Text(byGender(male: "وش حاب نناديك؟", female: "وش حابة نناديك؟"))
                .font(.title.bold())
                .multilineTextAlignment(.center)
            Text("نُجيمة بتناديك باسمك داخل التطبيق")
                .font(.subheadline)
                .foregroundStyle(AppTheme.textSecondary)
                .multilineTextAlignment(.center)

            VStack(alignment: .leading, spacing: 10) {
                Text("اسمك").font(.subheadline.weight(.semibold))
                TextField(byGender(male: "اكتب اسمك", female: "اكتبي اسمك"), text: $name)
                    .font(.body)
                    .foregroundStyle(AppTheme.textSecondary)
                    .multilineTextAlignment(.leading)
                    .textContentType(.givenName)
                    .submitLabel(.done)
                    .focused($nameFocused)
                    .onSubmit { nameFocused = false }
                    .padding(.horizontal, 20)
                    .frame(height: 56)
                    .background(AppTheme.field, in: RoundedRectangle(cornerRadius: 18))
                    .tint(AppTheme.accent)
            }
            .padding(.top, 28)
        }
        .frame(maxWidth: .infinity)
    }

    // 4. Light your first star: tap a sample habit and watch the star and its points light up.
    // A sample only; nothing is saved.
    private var firstStarStep: some View {
        VStack(spacing: 20) {
            VStack(spacing: 10) {
                Text(byGender(male: "جرب تضوي أول نجمة", female: "جربي تضوين أول نجمة"))
                    .font(.title.bold())
                Text(litFirstStar
                     ? byGender(male: "كذا! كل عادة تخلصها تعطيك ٥ نقاط، ولما توصل ١٠٠ نقطة تكتمل نجمتك",
                                female: "كذا! كل عادة تخلصينها تعطيك ٥ نقاط، ولما توصل ١٠٠ نقطة تكتمل نجمتك")
                     : byGender(male: "اضغط على العادة كأنك خلصتها",
                                female: "اضغطي على العادة كأنك خلصتيها"))
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .multilineTextAlignment(.center)
            .padding(.top, 8)

            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [Theme.starLit.opacity(litFirstStar ? 0.35 : 0), .clear],
                                         center: .center, startRadius: 0, endRadius: 120))
                Image(systemName: litFirstStar ? "star.fill" : "star")
                    .font(.system(size: 110, weight: .regular))
                    .foregroundStyle(litFirstStar ? Theme.starLit : AppTheme.border)
                    .scaleEffect(litFirstStar ? 1 : 0.85)
            }
            .frame(height: 210)
            .accessibilityHidden(true)

            VStack(spacing: 8) {
                ProgressView(value: litFirstStar ? 5 : 0, total: 100)
                    .tint(AppTheme.accent)
                HStack {
                    Text("+٥ نقاط")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(AppTheme.accent)
                        .opacity(litFirstStar ? 1 : 0)
                    Spacer()
                    Text("\(arabicNumber(litFirstStar ? 5 : 0)) / \(arabicNumber(100))")
                        .font(.footnote)
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }

            Button {
                withAnimation(reduceMotion ? nil : .spring(duration: 0.5, bounce: 0.3)) { litFirstStar = true }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "book")
                        .font(.system(size: 18))
                        .foregroundStyle(AppTheme.accent)
                        .frame(width: 44, height: 44)
                        .background(AppTheme.field, in: Circle())
                    Text("قراءة ١٠ صفحات")
                        .font(.body.weight(.semibold))
                    Spacer()
                    Image(systemName: litFirstStar ? "checkmark.circle.fill" : "circle")
                        .font(.title2)
                        .foregroundStyle(AppTheme.accent)
                }
                .padding(14)
                .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 18))
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(AppTheme.border, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .disabled(litFirstStar)
            .accessibilityAddTraits(litFirstStar ? .isSelected : [])
        }
        .sensoryFeedback(.success, trigger: litFirstStar)
    }
}
