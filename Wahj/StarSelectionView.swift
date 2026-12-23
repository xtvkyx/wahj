import SwiftUI

enum StarProgress {
    static var names: [String] { [
        String(localized: "الدب الأصغر"), String(localized: "الدب الأكبر"), String(localized: "ذات الكرسي"),
        String(localized: "الجبار"), String(localized: "العقرب"), String(localized: "التنين"),
        String(localized: "سهيل"), String(localized: "الثريا"), String(localized: "المرزم"),
        String(localized: "السماك"), String(localized: "الجوزاء"), String(localized: "الغميصاء"),
        String(localized: "النثرة"), String(localized: "الشعرى اليمانية")
    ] }

    static let pointsPerStar = HabitProgress.pointsPerConstellation
    // Completing a habit for the day gives 5 points (see HabitIntroView).
    // النقاط نفسها تُحسب من سجل الإنجازات في HabitStore (Shared/HabitProgress.swift).
    static let pointsPerHabit = HabitProgress.pointsPerCompletion
}

struct StarSelectionView: View {
    @Environment(\.dismiss) private var dismiss
    // نقاط كل مجموعة وفتحها من مصدر البيانات المشترك.
    @Environment(HabitStore.self) private var store

    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @AppStorage("selectedStarIndex")
    private var selectedStar = -1
    
    @State private var showAddHabit = false

    // Looking at a star before deciding (2026-12-22): a tap only previews it here, never writes
    // selectedStarIndex, saves a choice, or routes points — only confirming (the main button, or
    // the optional "add a habit" one) commits the preview as the real choice. nil before any tap
    // this time the screen is open, or once nothing can be previewed (switching is blocked while
    // the real choice already has progress).
    @State private var previewIndex: Int?

    private var effectiveSelection: Int {
        previewIndex ?? selectedStar
    }

    // Writes the preview (if any) into the real, saved choice — see
    // HabitProgress.Constellations.confirmedSelection for the actual decision (also covers the
    // no-preview and switching-no-longer-allowed cases).
    private func confirmSelection() {
        selectedStar = store.constellations.confirmedSelection(current: selectedStar, preview: previewIndex)
        previewIndex = nil
    }

    // نربط هذا الإجراء بصفحة إضافة العادة عند تجهيزها.
    var onAddHabit: () -> Void = {}

    // عند عرض الصفحة كتبويب «نجمتي» يظهر شريط التبويبات بدل زر الرجوع.
    var selectedTab: Binding<Int>? = nil

    // Onboarding: the main button adds the first habit. Choosing the next star (My Sky):
    // the main button closes the screen, and adding a habit is optional (Lamis/StarSelectionPurpose.swift).
    var purpose: StarSelectionPurpose = .onboarding

    // In the guided onboarding: its progress indicator (Lamis/OnboardingProgress.swift).
    var progressStep: (index: Int, total: Int)? = nil

    private let pink = AppTheme.accent

    private var validSelection: Bool {
        (0..<HabitProgress.constellationCount).contains(effectiveSelection)
            && store.constellations.isSelectable(effectiveSelection)
    }

    // The large card is fixed when the screen opens. If it followed every tap, the tapped card
    // would leave the grid and the previous one come back, so cards swapped places on each choice.
    @State private var featuredAtOpen: Int?

    private var featuredIndex: Int {
        featuredAtOpen ?? (validSelection ? selectedStar : 0)
    }

    var body: some View {
        ZStack {
            SpaceBackground()

            VStack(spacing: 26) {
                header

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        card(featuredIndex, featured: true)
                            .padding(.top, 4)

                        LazyVGrid(
                            columns: [
                                GridItem(.flexible(), spacing: 12),
                                GridItem(.flexible(), spacing: 12)
                            ],
                            spacing: 14
                        ) {
                            ForEach(
                                (0..<HabitProgress.constellationCount).filter { $0 != featuredIndex },
                                id: \.self
                            ) { index in
                                card(index, featured: false)
                            }
                        }
                    }
                    .padding(.bottom, 8)
                }

                if let progressStep {
                    OnboardingProgress(current: progressStep.index, total: progressStep.total)
                }

                Button {
                    confirmSelection()
                    switch purpose.mainAction {
                    case .addHabit: showAddHabit = true
                    case .done: dismiss()
                    }
                } label: {
                    Text(purpose.mainAction == .done ? String(localized: "تم") : byGender(male: String(localized: "أضف عاداتك"), female: String(localized: "أضيفي عاداتك")))
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(
                            AppTheme.background
                        )
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(pink, in: Capsule())
                        // الظل تحت الزر فقط، مو على النص
                        .compositingGroup()
                        .shadow(
                            color: AppTheme.accentShadow,
                            radius: 0,
                            y: 5
                        )
                }
                .buttonStyle(.plain)
                .disabled(!validSelection)
                .padding(.horizontal, 10)
                .padding(.bottom, selectedTab == nil && !purpose.offersOptionalHabit ? 24 : 0)

                // Choosing the next star: adding a habit is offered, never required.
                if purpose.offersOptionalHabit {
                    Button(byGender(male: String(localized: "أضف عادة جديدة"), female: String(localized: "أضيفي عادة جديدة"))) {
                        confirmSelection()
                        showAddHabit = true
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(pink)
                    .frame(minHeight: 44)
                    .disabled(!validSelection)
                    .padding(.bottom, selectedTab == nil ? 16 : 0)
                }

                if let selectedTab {
                    BottomTabBar(selected: selectedTab)
                        .padding(.bottom, 8)
                }
            }
            .padding(.horizontal, 22)
            .padding(.top, 14)
        }
        .environment(\.layoutDirection, appLayoutDirection)
        // Add Habit opens as a bottom sheet, the same everywhere (Lamis/LamisView.swift).
        .sheet(isPresented: $showAddHabit) {
            AddHabitView()
        }        .onAppear {
            if !validSelection {
                selectedStar = 0
            }
            if featuredAtOpen == nil { featuredAtOpen = selectedStar }
        }
    }

    private var header: some View {
        // زر الرجوع أول شي = على اليمين بالعربي، والسهم يأشر يمين
        HStack {
            if selectedTab == nil {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.backward")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(pink)
                    .frame(width: 44, height: 44)
                    .background(
                        AppTheme.surface,
                        in: Circle()
                    )
                    .overlay {
                        Circle().stroke(pink, lineWidth: 1)
                    }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("رجوع")
            }

            Text(byGender(male: String(localized: "اختار نجمتك"), female: String(localized: "اختاري نجمتك")))
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(AppTheme.text)

            Spacer()

            // Onboarding only: choosing a star isn't required (Lamis, 2026-12-12). Skipping keeps
            // the first star selected and opens the app; another star can be chosen from My Sky.
            if purpose == .onboarding && selectedTab == nil {
                Button("تخطي") {
                    hasCompletedOnboarding = true
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(pink)
                .frame(minHeight: 44)
            }
        }
        .frame(minHeight: 44)
    }

    private func card(
        _ index: Int,
        featured: Bool
    ) -> some View {
        // Before the first constellation is complete only Little Dipper can be chosen (as in
        // onboarding); after that, any one not completed yet is eligible to become the next star
        // (2026-12-18). Completed ones show their checkmark and can't be chosen again. Choosing a
        // star only unlocks that star (2026-12-22 correction); and once the chosen one has any
        // progress, every other eligible star stops being tappable too — switching away mid-progress
        // would silently abandon it, which is exactly the bug this closes (points only ever accrue
        // on one star at a time; see HabitStore.completionConstellation). Whether switching is
        // allowed at all is always decided from the real saved choice (selectedStar), never from a
        // preview that hasn't been confirmed yet.
        let canSwitch = store.constellations.canSwitchChoice(selected: selectedStar)
        let selectable = store.constellations.isSelectable(index) && (index == selectedStar || canSwitch)
        let locked = !store.constellations.isComplete(index)
            && !store.constellations.isActiveTarget(index, selected: effectiveSelection)
        let progress = store.constellationPoints(index)
        let selected = effectiveSelection == index

        return Button {
            // A tap only previews: it moves the "مختارة" badge and the glow here, on screen, but
            // never writes selectedStarIndex (so it can't route points or persist) until the person
            // confirms with the main button below.
            guard selectable else { return }

            withAnimation(.easeInOut(duration: 0.3)) {
                previewIndex = index
            }
        } label: {
            ZStack {
                ConstellationCardBackground(seed: index)

                VStack(alignment: .leading, spacing: 8) {
                    ConstellationDrawing(
                        index: index,
                        progress: Double(progress) / 100,
                        locked: locked
                    )
                    .frame(height: featured ? 140 : 88)
                    .padding(.horizontal, featured ? 24 : 4)

                    HStack(spacing: 6) {
                        Text(StarProgress.names[index])
                            .font(
                                .system(
                                    size: featured ? 20 : 15,
                                    weight: .bold
                                )
                            )
                            // Long names (e.g. "Al-Shira Al-Yamaniyyah") shrink to fit instead of
                            // truncating with an ellipsis; short names are unaffected since this
                            // only kicks in once the text doesn't fit at full size (2026-12-22).
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)

                        Spacer(minLength: 0)

                        if locked {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 11))
                                .foregroundStyle(AppTheme.onSkyAccent)
                        }
                    }
                    .foregroundStyle(AppTheme.onSky)

                    HStack {
                        Text("١٠٠ نقطة")
                            .font(.system(size: 11))
                            .foregroundStyle(AppTheme.onSkyAccent)

                        Spacer()

                        if selected {
                            Text("مختارة")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(AppTheme.onSkyAccentText)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 4)
                                .background(AppTheme.onSkyAccent, in: Capsule())
                        } else if progress == 100 {
                            Image(systemName: "checkmark")
                                .foregroundStyle(AppTheme.onSkyAccent)
                        }
                    }
                }
                .padding(14)
            }
            .frame(height: featured ? 230 : 164)
            .clipShape(RoundedRectangle(cornerRadius: 22))
            .overlay {
                RoundedRectangle(cornerRadius: 22)
                    .stroke(
                        selected ? AppTheme.onSkyAccent : AppTheme.onSkyAccent.opacity(0.12),
                        lineWidth: 1
                    )
            }
            .compositingGroup()
            .shadow(color: .black.opacity(0.3), radius: 0, y: 4)
        }
        .buttonStyle(.plain)
        .disabled(!selectable)
        .accessibilityLabel(
            String(localized: "\(StarProgress.names[index])، ١٠٠ نقطة، ")
            + (locked
               // Shown locked but still tappable to become the next star: say so, so VoiceOver
               // doesn't read it as inert.
               ? (selectable ? byGender(male: String(localized: "مقفلة، تقدر تختارها"),
                                        female: String(localized: "مقفلة، تقدرين تختارينها"))
                              : String(localized: "مقفلة"))
               : String(localized: "\(progress) من ١٠٠"))
        )
    }
}

struct ConstellationCardBackground: View {
    // Redraws when the color theme changes (drawn colors follow the theme).
    @Environment(\.wahjColorTheme) private var colorTheme
    let seed: Int

    var body: some View {
        let _ = colorTheme
        GeometryReader { geometry in
            ZStack {
                AppTheme.elevated

                Canvas { context, size in
                    // نقاط ثابتة حتى لا تتغير الخلفية عند الاختيار.
                    for i in 0..<36 {
                        let x = CGFloat(
                            (i * 73 + seed * 19 + 11) % 347
                        ) / 347 * size.width

                        let y = CGFloat(
                            (i * 47 + seed * 31 + 7) % 229
                        ) / 229 * size.height

                        let radius: CGFloat = i % 4 == 0 ? 0.9 : 0.55

                        context.fill(
                            Path(
                                ellipseIn: CGRect(
                                    x: x,
                                    y: y,
                                    width: radius * 2,
                                    height: radius * 2
                                )
                            ),
                            with: .color(
                                .white.opacity(i % 3 == 0 ? 0.75 : 0.35)
                            )
                        )
                    }

                    for inset: CGFloat in [0, 14] {
                        let rect = CGRect(
                            x: size.width * 0.55 + inset,
                            y: -size.width * 0.45 + inset,
                            width: size.width * 0.9,
                            height: size.width * 0.9
                        )

                        context.stroke(
                            Path(ellipseIn: rect),
                            // The original deep purple.
                            with: .color(Color(red: 78 / 255, green: 43 / 255, blue: 96 / 255).opacity(0.4)),
                            lineWidth: 1
                        )
                    }
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .clipped()
        }
        .accessibilityHidden(true)
    }
}

// رسم المجموعة النجمية. تستخدمه صفحة «اختار نجمتك» والرئيسية.
struct ConstellationDrawing: View {
    // Redraws when the color theme changes (drawn colors follow the theme).
    @Environment(\.wahjColorTheme) private var colorTheme
    let index: Int
    let progress: Double
    let locked: Bool
    // في الرئيسية يتقدم الضوء على مسار المجموعة: نجمة ثم خط ثم النجمة التالية،
    // ويضيء جزء من الخط التالي مع كل ٥ نقاط.
    var lightsAlongPath = false
    // نبض ضوئي خفيف للنجوم المضاءة (صفحة «سمائي»). يتوقف مع Reduce Motion.
    var pulse = false
    // Hides the faint dashed/white "ghost" of whatever hasn't lit up yet (2026-12-24, her
    // direction): an unearned star shouldn't show its full outline upfront — it should only
    // reveal itself as progress reaches it. Defaults to false so every existing caller (the
    // selection screens, which must keep showing the complete shape so people can see what
    // they're choosing, and My Sky's small background slots) is completely unaffected; only
    // Home, My Sky's own focused constellation, and Friends Sky opt in below.
    var revealsProgressively = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulsing = false

    private let gold = Color(
        red: 1,
        green: 235 / 255,
        blue: 166 / 255
    )

    // نقاط الرسم بنسب ثابتة، وليست أشكال نجوم خماسية.
    var points: [CGPoint] {
        let coordinates: [(CGFloat, CGFloat)]

        switch index {
        case 0: // الدب الأصغر، والمقبض ينتهي بالنجم القطبي
            coordinates = [
                (0.10, 0.47), (0.23, 0.70),
                (0.42, 0.45), (0.29, 0.24),
                (0.60, 0.25), (0.78, 0.34),
                (0.94, 0.48)
            ]

        case 1: // الدب الأكبر كما في فيقما
            coordinates = [
                (0.10, 0.22), (0.24, 0.10),
                (0.35, 0.23), (0.47, 0.43),
                (0.81, 0.47), (0.76, 0.88),
                (0.49, 0.81)
            ]

        case 2: // ذات الكرسي
            coordinates = [
                (0.12, 0.15), (0.29, 0.78),
                (0.50, 0.37), (0.70, 0.91),
                (0.88, 0.20)
            ]

        case 3: // الجبار: الكتفان والحزام والقدمان
            coordinates = [
                (0.30, 0.10), (0.70, 0.14),
                (0.39, 0.48), (0.50, 0.51),
                (0.61, 0.54), (0.24, 0.91),
                (0.76, 0.91)
            ]

        case 4: // العقرب: جسم ممتد وذيل معقوف
            coordinates = [
                (0.18, 0.10), (0.29, 0.25),
                (0.34, 0.43), (0.44, 0.63),
                (0.59, 0.80), (0.76, 0.87),
                (0.88, 0.73), (0.84, 0.57),
                (0.72, 0.59)
            ]

        case 5: // التنين
            coordinates = [
                (0.79, 0.11), (0.94, 0.15),
                (0.90, 0.34), (0.76, 0.32),
                (0.62, 0.43), (0.48, 0.27),
                (0.30, 0.29), (0.16, 0.45),
                (0.23, 0.66), (0.43, 0.82),
                (0.65, 0.86)
            ]

        case 7: // الثريا: ألمع تسعة نجوم في مواقعها الحقيقية (Hipparcos)، مصغّرة قليلًا عن الإطار
                // حتى تبان عنقودًا. مرتبة من الألمع: نير الثريا (Alcyone) أولًا
            coordinates = [
                (0.43, 0.59), (0.20, 0.62), (0.79, 0.58),
                (0.66, 0.43), (0.59, 0.68), (0.75, 0.37),
                (0.20, 0.57), (0.80, 0.48), (0.65, 0.32)
            ]

        case 8: // المرزم: هويته الفلكية المؤكدة هي بيتا الكلب الأكبر (Beta Canis Majoris، الاسم
                // المعتمد من الاتحاد الفلكي الدولي IAU عام 2016: Mirzam، "المُرزِم/النذير" الذي
                // يسبق طلوع الشعرى اليمانية) — مميّز بذلك عن إدخال الشعرى اليمانية المستقل
                // (index 13). الرسم نفسه رسم وهج الخاص (2026-12-12)، سهم مائل برأس مثلث يأشر لفوق
                // (2026-12-22: توثيق الهوية فقط، الرسم لم يتغيّر)
            coordinates = [
                (0.10, 0.86), (0.30, 0.68),
                (0.50, 0.54), (0.56, 0.24),
                (0.88, 0.14), (0.80, 0.46)
            ]

        case 9: // السماك: هويته الفلكية المؤكدة هي السماك الرامح (Arcturus، كوكبة العواء/Boötes) —
                // "الرامح" يحمل رمحًا (نجمًا مرافقًا صغيرًا)، بعكس السماك الأعزل الذي سُمي كذلك
                // لخلوّه من هذا المرافق؛ شكل الرسم القائم (رأس معيّن وعصا طويلة تحته) يطابق هذا
                // الاسم تحديدًا، لا الأعزل. الرسم نفسه رسم وهج الخاص (2026-12-12)
                // (2026-12-22: توثيق الهوية فقط، الرسم لم يتغيّر)
            coordinates = [
                (0.50, 0.06), (0.70, 0.26),
                (0.50, 0.46), (0.30, 0.26),
                (0.54, 0.68), (0.46, 0.92)
            ]

        case 10: // الجوزاء: منكبا الجبار (بتلجوز ويمين الجوزاء)، نجمتان متقاربتان بلا خط بينهما —
                 // عمدًا مختلفة عن رسم الجبار الكامل (index 3) رغم أنهما نفس الكوكبة فلكيًا؛ هذا
                 // التمثيل يقتصر على "الزوج" الذي يحمل الاسم تقليديًا، لا الشكل كاملًا. نقطة ثالثة
                 // صغيرة فوقهما لرأس الجوزاء (نجم Meissa الخافت الذي يتوسط الكتفين تقليديًا) تكسر
                 // تركيبة "نقطتين فقط" وتعطيها ظلًا هرميًا مميزًا؛ الكتفان متقاربان في السطوع
                 // (pointScales)، غير متصلين بالرأس — لا تحاكي شكل الغميصاء أو الشعرى (2026-12-22)
            coordinates = [
                (0.34, 0.46), (0.68, 0.42), (0.51, 0.16)
            ]

        case 11: // الغميصاء: الشعرى الشامية (Procyon) ورفيقها الخافت غميصة (Gomeisa)، كوكبة
                 // الكلب الأصغر الحقيقية لا تحوي غير هذين النجمين — نقطتان فقط، متباعدتان قطريًا
                 // (مسافة أطول من زوج الجوزاء)، بفارق سطوع واضح بينهما (pointScales)، بخط واحد
                 // طويل يربطهما؛ تعكس قصة «الأخت التي بقيت وحدها، أبعد وأخفت» (2026-12-22)
            coordinates = [
                (0.24, 0.32), (0.74, 0.76)
            ]

        case 12: // النثرة: عنقود المعلف (Praesepe/M44) في السرطان، يُرى بالعين المجردة كبقعة
                 // ضبابية بلا شكل محدد (أول من فرّق نجومه جاليليو بالتلسكوب) — خمس نقاط صغيرة
                 // متقاربة في وسط البطاقة (لا خطوط بينها إطلاقًا)، بين نجمي الحمارين الحارسين
                 // (Asellus Borealis/Australis) على الطرفين، أبعد وأكبر وضوحًا (pointScales) —
                 // تركيبة «عنقود محاط بحارسين» مختلفة تمامًا عن أي زوج آخر (2026-12-22)
            coordinates = [
                (0.07, 0.50), (0.93, 0.46),
                (0.47, 0.37), (0.59, 0.43),
                (0.52, 0.56), (0.41, 0.59),
                (0.49, 0.48)
            ]

        case 13: // الشعرى اليمانية: سيريوس، ألمع نجم في السماء، ورفيقه القزم الأبيض (سيريوس ب) —
                 // نقطتان متقاربتان جدًا (أقرب من كل الأزواج الأخرى)، بفارق حجم كبير بينهما
                 // (pointScales): نجمة مسيطرة ورفيقة خافتة جدًا بالكاد تُرى، كإشارة فنية إلى الرفيق
                 // الفلكي الحقيقي (غير مرئي بالعين المجردة فعليًا)، لا ادّعاء برؤيته. منزاحة إلى
                 // الركن السفلي (لا منتصف البطاقة تمامًا) حتى لا تختفي خلف أيقونة القفل المركزية
                 // (2026-12-22 تصحيح: كانت متوسطة البطاقة فعليًا فتغطيها الأيقونة بالكامل)
                 // — المسافة بين النقطتين زيدت قليلًا (2026-12-23: "أطول شوي، فيها حضور أكبر")
                 // مع بقاء نفس الهوية الصغيرة المميزة (أقرب زوج على الإطلاق يبقى كما هو)؛ طول
                 // الخط الواحد نفسه هو ما يكبر قليلًا، لا نقطة ثالثة ولا كوكبة مختلفة — ولأن
                 // الانحناء (curvedLine) يتناسب مع طول الخط، يصير أوضح تلقائيًا بلا أي تعديل
                 // عليه بنفسه.
            coordinates = [
                (0.62, 0.76), (0.76, 0.65)
            ]

        default: // سهيل: ألمع نجم في الجؤجؤ (القاعدة) يتقدم خط السفينة
            coordinates = [
                (0.12, 0.62), (0.31, 0.48),
                (0.49, 0.58), (0.66, 0.40),
                (0.83, 0.52), (0.92, 0.28)
            ]
        }

        return coordinates.map { CGPoint(x: $0.0, y: $0.1) }
    }

    // ترتيب خطوط المسار؛ الضوء يمشي عليها بالتسلسل.
    var edges: [(Int, Int)] {
        switch index {
        case 0:
            return [
                (0, 1), (1, 2), (2, 3), (3, 0),
                (2, 4), (4, 5), (5, 6)
            ]

        case 1:
            return [
                (0, 1), (1, 2), (2, 3),
                (3, 4), (4, 5), (5, 6), (6, 3)
            ]

        case 3:
            return [
                (0, 1), (0, 2), (1, 4),
                (2, 3), (3, 4), (2, 5), (4, 6)
            ]

        case 5:
            return [
                (0, 1), (1, 2), (2, 3), (3, 0),
                (3, 4), (4, 5), (5, 6), (6, 7),
                (7, 8), (8, 9), (9, 10)
            ]

        case 7:
            // الثريا: كانت بدون خطوط (edges فاضية عمدًا)، فتبان نقاط متفرقة. الحين خطوطها
            // تمشي على العنقود: تبدأ من نير الثريا (الألمع) وتدور حول العنقود، ثم الذيل لأطلس.
            return [
                (0, 3), (3, 8), (8, 5), (5, 7), (7, 2),
                (2, 4), (4, 0), (0, 1), (1, 6)
            ]

        case 8:
            // المرزم (بيتا الكلب الأكبر، Mirzam — انظر توثيق الهوية عند case 8 في points):
            // العصا ثم الرأس المثلث
            return [
                (0, 1), (1, 2), (2, 3),
                (3, 4), (4, 5), (5, 2)
            ]

        case 9:
            // السماك الرامح (Arcturus — انظر توثيق الهوية عند case 9 في points): المعيّن ثم العصا
            return [
                (0, 1), (1, 2), (2, 3),
                (3, 0), (2, 4), (4, 5)
            ]

        case 10, 11, 13:
            // الجوزاء (الكتفان فقط، النقطة 2 — الرأس — بلا اتصال عمدًا)، الغميصاء، الشعرى اليمانية:
            // كل واحدة زوج حقيقي (كتفان/نجم ورفيقه)، فوصلة منحنية واحدة تربط الزوج — ليست شكلًا
            // مخترعًا، فقط تربط نجمين مرتبطين فعلًا بالتراث (2026-12-22).
            return [(0, 1)]

        case 12:
            // النثرة: نفس مواضع النقاط كما هي (2026-12-22) — تفضيل بصري متعمد هذه المرة على
            // الدقة الفلكية الصارمة (2026-12-23): بدل ترك النقاط مبعثرة بلا خطوط، سلسلة واحدة
            // منحنية تمر بكل نقطة مرة واحدة من حارس إلى حارس عبر العنقود (0→5→6→2→3→4→1)، فتُقرأ
            // كشكل واحد متماسك بدل سبع نقاط منفصلة، مع بقاء نفس أسلوب الانحناء الناعم المستخدم
            // في كل خط آخر (curvedLine) دون أي تعديل عليه.
            return [(0, 5), (5, 6), (6, 2), (2, 3), (3, 4), (4, 1)]

        default:
            return (0..<(points.count - 1)).map { ($0, $0 + 1) }
        }
    }

    // Relative visual weight of each point (1 = this drawing's normal dot/glow size). Every
    // existing drawing keeps its original uniform dots (unlisted here, so it falls to the
    // default of all 1s) — this exists so a design can show real relative brightness/prominence
    // instead of every star looking like an identical dot regardless of which real star it is
    // (2026-12-22, in response to the four new pairs/cluster reading as too similar to each other).
    var pointScales: [CGFloat] {
        switch index {
        case 10: return [1.0, 1.05, 0.5]            // الجوزاء: two near-equal shoulders, small quiet head
        case 11: return [1.25, 0.55]                // الغميصاء: Procyon prominent, Gomeisa much fainter
        case 12: return [1.3, 1.3, 0.55, 0.55, 0.55, 0.55, 0.55]   // النثرة: guards larger than the cluster
        case 13: return [1.6, 0.35]                 // الشعرى اليمانية: Sirius dominant, barely-there companion
        default: return Array(repeating: 1, count: points.count)
        }
    }

    private func scale(for i: Int) -> CGFloat {
        pointScales.indices.contains(i) ? pointScales[i] : 1
    }

    // Where the locked-state lock indicator sits (2026-12-23): every existing design keeps it
    // dead-center (unlisted here, falls to the default), exactly as before. النثرة is the one
    // exception — its five real cluster stars are honestly placed near the card's center (a tight
    // real cluster, not spread out), which the lock icon then sat directly on top of. Moving the
    // icon instead of the stars keeps the cluster's real relative positions untouched; the open
    // band above the cluster (nothing else is placed above y ≈ 0.37 in that drawing) is where it
    // moves to.
    var lockPosition: (x: CGFloat, y: CGFloat) {
        switch index {
        case 12: return (0.5, 0.14)
        default: return (0.5, 0.5)
        }
    }

    // Floors/caps under each rendered size (2026-12-22, revised after comparing real screenshots):
    // a `pointScales` value shows real relative brightness, but a fainter star must stay visible,
    // never shrink to nothing. The lit state (gold circle + sparkle, 11–28pt) has plenty of room
    // to show the full brightness range clearly, since nothing else on the card is that size or
    // color. The UNLIT state is different: its dots sit directly against the card's own decorative
    // background texture (ConstellationCardBackground draws ~36 seeded dots up to 1.8pt at up to
    // 0.75 opacity) — a size difference alone got lost in that noise in practice, so the unlit
    // range is deliberately compressed (2.8–3.6pt) rather than following the full brightness scale
    // down to near-zero; existing uniform-scale designs (scale == 1 → 3pt) land inside that band
    // unchanged. Pure, directly testable (WahjTests/NewConstellationsTests.swift).
    static func unlitDotSize(scale: CGFloat) -> CGFloat { min(max(3 * scale, 2.8), 3.6) }
    static func litCircleSize(scale: CGFloat) -> CGFloat { max(18 * scale, 11) }
    static func sparkleSize(scale: CGFloat) -> CGFloat { max(14 * scale, 9) }

    // A gentle curve instead of a ruler-straight line between two stars (2026-12-22): the star
    // positions themselves still come only from `points` (real relative positions where research
    // supports them); this only changes how two of them are visually joined, so it applies the
    // same way to every constellation without touching anyone's point data. The bulge direction
    // alternates by edge index so a multi-segment path doesn't bow the same way all along it,
    // which would look mechanical rather than flowing.
    private func curvedLine(from a: CGPoint, to b: CGPoint, edgeIndex: Int) -> Path {
        Path { path in
            path.move(to: a)
            let dx = b.x - a.x, dy = b.y - a.y
            let length = max((dx * dx + dy * dy).squareRoot(), 1)
            let mid = CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
            let bulge = length * 0.12 * (edgeIndex.isMultiple(of: 2) ? 1 : -1)
            let control = CGPoint(x: mid.x - dy / length * bulge, y: mid.y + dx / length * bulge)
            path.addQuadCurve(to: b, control: control)
        }
    }

    var body: some View {
        let _ = colorTheme
        GeometryReader { geometry in
            let positions = points.map {
                CGPoint(
                    x: $0.x * geometry.size.width,
                    y: $0.y * geometry.size.height
                )
            }

            let litCount = min(
                points.count,
                Int(progress * Double(points.count))
            )

            ZStack {
                if lightsAlongPath {
                    pathEdges(positions: positions)
                } else {
                ForEach(edges.indices, id: \.self) { i in
                    let edge = edges[i]
                    let lit = !locked
                        && edge.0 < litCount
                        && edge.1 < litCount
                    let hidden = revealsProgressively && !lit

                    curvedLine(from: positions[edge.0], to: positions[edge.1], edgeIndex: i)
                    .stroke(
                        // Clearly above the card's own decorative background (2026-12-22, revised):
                        // ConstellationCardBackground draws ~36 seeded dots at up to 0.75 opacity,
                        // which made a line at 0.36 read as part of the noise, not a real shape —
                        // sparse designs (one or two points, a single line) have nothing else to
                        // read a shape from, so the line needs to unambiguously outrank that noise.
                        hidden ? Color.clear : (lit ? gold : Color.white.opacity(0.85)),
                        style: StrokeStyle(
                            lineWidth: lit ? 3 : 1.6,
                            lineCap: .round,
                            dash: lit ? [] : [2, 4]
                        )
                    )
                    .shadow(
                        color: lit ? gold.opacity(0.8) : .clear,
                        radius: 5
                    )
                }
                }

                ForEach(positions.indices, id: \.self) { i in
                    let lit = lightsAlongPath
                        ? isStarLitAlongPath(i)
                        : !locked && i < litCount
                    let scale = scale(for: i)

                    let litSize = Self.litCircleSize(scale: scale)
                    let sparkleSize = Self.sparkleSize(scale: scale)
                    let dotSize = Self.unlitDotSize(scale: scale)

                    ZStack {
                        if lit {
                            Circle()
                                .fill(gold.opacity(pulse ? (pulsing ? 0.5 : 0.22) : 0.28))
                                .frame(width: litSize, height: litSize)
                                .scaleEffect(pulse && pulsing ? 1.3 : 1)
                                .blur(radius: 4)

                            Image(systemName: "sparkle")
                                .font(.system(size: sparkleSize))
                                .foregroundStyle(gold)
                        } else if !revealsProgressively {
                            // Opacity clearly above the card background's own dots (max 0.75,
                            // ConstellationCardBackground) so a real star point never reads as
                            // part of the decorative noise behind it (2026-12-22, revised).
                            Circle()
                                .fill(Color.white.opacity(locked ? 0.9 : 0.8))
                                .frame(width: dotSize, height: dotSize)
                        }
                    }
                    .position(positions[i])
                }

                if locked {
                    Image(systemName: "lock")
                        .font(.system(size: 15))
                        .foregroundStyle(
                            AppTheme.accent
                        )
                        .frame(width: 36, height: 36)
                        .background(
                            AppTheme.elevated,
                            in: Circle()
                        )
                        .overlay {
                            Circle()
                                .stroke(.white.opacity(0.65), lineWidth: 1)
                        }
                        .position(
                            x: lockPosition.x * geometry.size.width,
                            y: lockPosition.y * geometry.size.height
                        )
                }
            }
        }
        // تثبيت اتجاه الرسومات حتى لا تنعكس مع العربية.
        .environment(\.layoutDirection, .leftToRight)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.8), value: progress)
        .accessibilityHidden(true)
        .onAppear {
            guard pulse, !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                pulsing = true
            }
        }
    }

    // MARK: - Lighting along the path

    // How much of edge i is lit (0...1). The whole path is split evenly between the edges.
    private func edgeFill(_ i: Int) -> Double {
        guard !locked else { return 0 }
        let along = min(max(progress, 0), 1) * Double(edges.count)
        return min(max(along - Double(i), 0), 1)
    }

    // A star lights up when the light reaches it.
    private func isStarLitAlongPath(_ star: Int) -> Bool {
        guard !locked, progress > 0 else { return false }
        if progress >= 1 { return true }
        // A cluster without lines (الثريا): its stars light one by one, evenly, in order.
        if edges.isEmpty { return progress * Double(points.count) > Double(star) }
        return edges.indices.contains { i in
            (edges[i].0 == star && edgeFill(i) > 0) || (edges[i].1 == star && edgeFill(i) >= 1)
        }
    }

    // The remaining path stays faint; the lit part is gold, including part of the next line.
    private func pathEdges(positions: [CGPoint]) -> some View {
        ForEach(edges.indices, id: \.self) { i in
            let edge = edges[i]
            let line = curvedLine(from: positions[edge.0], to: positions[edge.1], edgeIndex: i)

            ZStack {
                if !revealsProgressively {
                    line.stroke(
                        Color.white.opacity(0.28),
                        style: StrokeStyle(lineWidth: 1.2, lineCap: .round, dash: [2, 4])
                    )
                }

                line.trim(from: 0, to: edgeFill(i))
                    .stroke(gold, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .shadow(color: gold.opacity(0.8), radius: 5)
                    .opacity(edgeFill(i) > 0 ? 1 : 0)
            }
        }
    }
}

#Preview {
    StarSelectionView()
        .environment(HabitStore.preview)
}
