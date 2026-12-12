//
//  AddHabitView.swift
//  Wahj
//
//  Created by ghala alshreef on 07/06/1448 AH.
//

import SwiftUI

// صفحة إضافة/تعديل العادة: تصميم غلا مع وظائف صفحة لميس
// (عدد المرات في اليوم، وضع التعديل، والحفظ في HabitStore المشترك).
struct AddHabitView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(HabitStore.self) private var store

    @AppStorage("selectedStarIndex")
    private var selectedStar = 0

    // بعد أول عادة ينتقل التطبيق من صفحات البداية إلى الصفحات الرئيسية.
    @AppStorage("hasCompletedOnboarding")
    private var hasCompletedOnboarding = false
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // عند تمرير عادة، الصفحة تعدّلها بدل إضافة عادة جديدة.
    private let editing: Habit?

    @State private var habitName: String
    @State private var selectedIcon: String

    // أرقام الأيام بترتيب الأسبوع: السبت = ٠ ... الجمعة = ٦ (مثل HabitStore)
    @State private var selectedDays: Set<Int>

    @State private var reminderEnabled: Bool

    @State private var reminderTime: Date

    @State private var dailyGoal: Int
    @State private var duration: Int
    @State private var showTimePicker = false
    // Tapping the duration opens a wheel (faster than many + / - taps).
    @State private var showDurationPicker = false
    @State private var pendingDuration = 21
    private let durationRange = 1...365
    // Times a day: tapping the value opens a wheel.
    @State private var showDailyGoalPicker = false
    @State private var pendingDailyGoal = 1
    private let dailyGoalRange = 1...50
    @State private var showSavedMessage = false
    // A new habit is added once: a second tap (or a double tap) before the "saved" alert
    // closes the page used to add the same habit again.
    @State private var didAddHabit = false
    @State private var errorMessage = ""
    @State private var showError = false

    @FocusState private var nameFocused: Bool

    // The form as it opened (Lamis/HabitDraft.swift): with unsaved changes the sheet can't be
    // swiped away, and the close button asks before leaving.
    private let initialDraft: HabitDraft
    @State private var isConfirmingLeave = false
    // Nujaima explains notifications before iOS asks (Lamis/NotificationExplanation.swift).
    @State private var isExplainingNotifications = false
    // The explanation came from saving (save when it closes), not from turning the reminder on.
    @State private var savesAfterExplanation = false

    init(editing: Habit? = nil) {
        self.editing = editing
        _habitName = State(initialValue: editing?.name ?? "")
        _selectedIcon = State(initialValue: editing?.icon ?? "book")
        _selectedDays = State(initialValue: editing?.days ?? Set(0...4))
        _reminderEnabled = State(initialValue: editing?.reminderEnabled ?? true)
        _reminderTime = State(
            initialValue: editing?.reminderTime
                ?? Calendar.current.date(
                    bySettingHour: 20, minute: 30, second: 0, of: .now
                ) ?? .now
        )
        _dailyGoal = State(initialValue: editing?.dailyGoal ?? 1)
        _duration = State(initialValue: editing?.durationDays ?? 21)
        initialDraft = HabitDraft(name: _habitName.wrappedValue, icon: _selectedIcon.wrappedValue,
                                  days: _selectedDays.wrappedValue, reminderEnabled: _reminderEnabled.wrappedValue,
                                  reminderTime: _reminderTime.wrappedValue, dailyGoal: _dailyGoal.wrappedValue,
                                  duration: _duration.wrappedValue)
    }

    private var draft: HabitDraft {
        HabitDraft(name: habitName, icon: selectedIcon, days: selectedDays, reminderEnabled: reminderEnabled,
                   reminderTime: reminderTime, dailyGoal: dailyGoal, duration: duration)
    }

    // Changed since the sheet opened and not saved yet (a new habit counts as saved once added).
    private var hasUnsavedChanges: Bool {
        !didAddHabit && draft != initialDraft
    }

    // «ابدأ رحلتك» only for the very first habit; after that a plain «أضف عادة».
    // Fixed when the sheet opens, so the label doesn't change at the moment of saving.
    @State private var isFirstHabit: Bool?

    private var saveButtonTitle: String {
        if editing != nil { return String(localized: "حفظ") }
        return (isFirstHabit ?? store.habits.isEmpty)
            ? byGender(male: String(localized: "ابدأ رحلتك"), female: String(localized: "ابدئي رحلتك"))
            : byGender(male: String(localized: "أضف عادة"), female: String(localized: "أضيفي عادة"))
    }

    // The close button: straight away when nothing changed, otherwise ask first.
    private func close() {
        if hasUnsavedChanges {
            isConfirmingLeave = true
        } else {
            dismiss()
        }
    }

    private let pink = AppTheme.accent

    private let surface = AppTheme.field

    private let rowColor = AppTheme.surface

    private let borderColor = AppTheme.border

    private let icons = [
        "book", "waterbottle", "figure.walk", "heart", "clock",
        "figure.run", "dumbbell", "fork.knife", "bed.double", "moon.stars",
        "pencil", "leaf", "pills", "music.note", "hands.sparkles"
    ]

    // أسماء الأيقونات لـ VoiceOver
    private let iconNames = [
        "book": String(localized: "كتاب"), "waterbottle": String(localized: "مويه"),
        "figure.walk": String(localized: "مشي"), "heart": String(localized: "قلب"),
        "clock": String(localized: "ساعة"), "figure.run": String(localized: "جري"),
        "dumbbell": String(localized: "رياضة"), "fork.knife": String(localized: "أكل"),
        "bed.double": String(localized: "نوم"), "moon.stars": String(localized: "ليل"),
        "pencil": String(localized: "كتابة"), "leaf": String(localized: "طبيعة"),
        "pills": String(localized: "دواء"), "music.note": String(localized: "موسيقى"),
        "hands.sparkles": String(localized: "نظافة")
    ]

    private let dayLabels = [String(localized: "س"), String(localized: "ح"), String(localized: "ن"), String(localized: "ث"), String(localized: "ر"), String(localized: "خ"), String(localized: "ج")]

    private let dayNames = [
        String(localized: "السبت"), String(localized: "الأحد"), String(localized: "الاثنين"),
        String(localized: "الثلاثاء"), String(localized: "الأربعاء"), String(localized: "الخميس"), String(localized: "الجمعة")
    ]

    private var canSave: Bool {
        !habitName.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty && !selectedDays.isEmpty
    }

    var body: some View {
        ZStack {
            SpaceBackground()

            VStack(spacing: 24) {
                header

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 22) {
                        // New habit: a few ideas to start with (Lamis/HabitSuggestions.swift).
                        if editing == nil {
                            suggestionsSection
                        }
                        nameSection
                        iconSection
                        daysSection

                        reminderSection
                            .padding(.top, 14)

                        dailyGoalSection

                        durationSection
                    }
                    .padding(.top, 10)
                    .padding(.bottom, 20)
                }
                .scrollDismissesKeyboard(.interactively)

                Button {
                    requestSave()
                } label: {
                    Text(saveButtonTitle)
                        .scaledFont(size: 17, weight: .bold)
                        .foregroundStyle(
                            AppTheme.background
                        )
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 56)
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
                .disabled(!canSave || didAddHabit)
                .opacity(canSave && !didAddHabit ? 1 : 0.55)
                .padding(.horizontal, 10)
                .padding(.bottom, 24)
            }
            .padding(.horizontal, 22)
            .padding(.top, 8)
        }
        .foregroundStyle(AppTheme.text)
        .environment(\.layoutDirection, appLayoutDirection)
        .sheet(isPresented: $showTimePicker) {
            timePickerSheet
        }
        .sheet(isPresented: $showDurationPicker) {
            durationPickerSheet
        }
        .sheet(isPresented: $showDailyGoalPicker) {
            dailyGoalPickerSheet
        }
        .toolbar(.hidden, for: .navigationBar)
        // A bottom sheet: swipe down to close, unless there are unsaved changes.
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled(hasUnsavedChanges)
        // A sheet has no tab bar: no extra room at the end of the form (Lamis/TabSwitchTransition.swift).
        .withoutTabBarRoom()
        .onAppear { isFirstHabit = store.habits.isEmpty }
        .notificationExplanation(.reminder, isPresented: $isExplainingNotifications) {
            if savesAfterExplanation {
                savesAfterExplanation = false
                saveHabit()
            }
        }
        // Turning the reminder on is an explicit request: explain even after an earlier "Not now".
        .onChange(of: reminderEnabled) { _, isOn in
            guard isOn else { return }
            Task {
                let status = await NotificationExplanation.currentStatus()
                if NotificationExplanation.shouldAsk(status: status, wantsNotifications: true,
                                                     declined: NotificationExplanation.declined, explicit: true) {
                    nameFocused = false
                    isExplainingNotifications = true
                }
            }
        }
        .confirmationDialog(byGender(male: String(localized: "تبي تطلع بدون حفظ؟"), female: String(localized: "تبين تطلعين بدون حفظ؟")), isPresented: $isConfirmingLeave, titleVisibility: .visible) {
            Button(byGender(male: String(localized: "اطلع بدون حفظ"), female: String(localized: "اطلعي بدون حفظ")), role: .destructive) { dismiss() }
            Button(byGender(male: String(localized: "كمل"), female: String(localized: "كملي")), role: .cancel) {}
        } message: {
            Text(byGender(male: String(localized: "التغييرات اللي سويتها ما راح تنحفظ."), female: String(localized: "التغييرات اللي سويتيها ما راح تنحفظ.")))
        }
        .alert("تم حفظ عادتك", isPresented: $showSavedMessage) {
            Button("تمام") {
                hasCompletedOnboarding = true
                dismiss()
            }
        } message: {
            Text("حفظنا اسم العادة وأيامها ومدتها ووقت التذكير.")
        }
        .alert("ما قدرنا نحفظ", isPresented: $showError) {
            Button("تمام", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }

    private var header: some View {
        // The page is a bottom sheet: a close button (same place and style), not a back arrow.
        HStack {
            Button {
                close()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(pink)
                    .frame(width: 44, height: 44)
                    .background(WahjGlass(shape: Circle()))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("إغلاق")

            Text(editing == nil ? byGender(male: String(localized: "أضف عادة"), female: String(localized: "أضيفي عادة")) : String(localized: "تعديل العادة"))
                .scaledFont(size: 24, weight: .bold)

            Spacer()

            // Onboarding only: the first habit isn't required (Lamis, 2026-12-12). Skipping opens
            // the app with no habits; habits are added later from عاداتي.
            if editing == nil && !hasCompletedOnboarding {
                Button("تخطي") {
                    hasCompletedOnboarding = true
                    dismiss()
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(pink)
                .frame(minHeight: 44)
            }
        }
    }

    private var suggestionsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel(byGender(male: String(localized: "أفكار تبدأ فيها"), female: String(localized: "أفكار تبدئين فيها")))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(HabitSuggestions.all) { suggestion in
                        Button {
                            habitName = suggestion.title
                            selectedIcon = suggestion.icon
                        } label: {
                            Label(suggestion.title, systemImage: suggestion.icon)
                                .scaledFont(size: 14, weight: .semibold)
                                .foregroundStyle(pink)
                                .padding(.horizontal, 14)
                                .frame(minHeight: 40)
                                .background(habitName == suggestion.title ? pink.opacity(0.22) : surface, in: Capsule())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(habitName == suggestion.title ? .isSelected : [])
                    }
                }
            }
            // Same as the icon row: runs to the screen edge instead of being cut at the margin.
            .padding(.horizontal, -22)
            .contentMargins(.horizontal, 22, for: .scrollContent)
        }
    }

    private var nameSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel(String(localized: "اسم العادة"))

            TextField("قراءة ١٠ صفحات", text: $habitName)
                .scaledFont(size: 16)
                .multilineTextAlignment(.leading)
                .tint(pink)
                .padding(.horizontal, 18)
                .frame(minHeight: 56)
                .background(
                    surface,
                    in: RoundedRectangle(cornerRadius: 18)
                )
                .focused($nameFocused)
                .submitLabel(.done)
                .onSubmit {
                    nameFocused = false
                }
        }
    }

    private var iconSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel(String(localized: "الأيقونة"))

            // صف واحد يتسحب يمين ويسار؛ الأيقونة السادسة تبان نصها عشان يعرف إن فيه أكثر
            ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(icons, id: \.self) { icon in
                    Button {
                        selectedIcon = icon
                    } label: {
                        Image(systemName: icon)
                            .font(.system(size: 22))
                            .foregroundStyle(pink)
                            .frame(width: 60, height: 56)
                            // Selected: a soft tint of the theme's accent (mauve) with a thin outline.
                            .background(
                                selectedIcon == icon ? pink.opacity(0.22) : surface,
                                in: RoundedRectangle(cornerRadius: 18)
                            )
                            .overlay {
                                if selectedIcon == icon {
                                    RoundedRectangle(cornerRadius: 18)
                                        .stroke(pink.opacity(0.55), lineWidth: 1.5)
                                }
                            }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(iconNames[icon] ?? String(localized: "أيقونة"))
                    .accessibilityAddTraits(
                        selectedIcon == icon ? .isSelected : []
                    )
                }
            }
            }
            // الصف يوصل لطرف الشاشة بدل ما ينقص عند الهامش
            .padding(.horizontal, -22)
            .contentMargins(.horizontal, 22, for: .scrollContent)
        }
    }

    private var daysSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel(String(localized: "الأيام"))

            // One row as before; at accessibility text sizes two rows (4 + 3), so the bigger
            // letters fit and every day stays visible and tappable.
            if dynamicTypeSize.isAccessibilitySize {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 7), count: 4), spacing: 7) {
                    dayChips
                }
            } else {
                HStack(spacing: 7) {
                    dayChips
                }
            }
        }
    }

    private var dayChips: some View {
        ForEach(dayLabels.indices, id: \.self) { index in
            let day = index
            let selected = selectedDays.contains(day)

            Button {
                if selected {
                    selectedDays.remove(day)
                } else {
                    selectedDays.insert(day)
                }
            } label: {
                Text(dayLabels[index])
                    .scaledFont(size: 16, weight: .semibold)
                    .foregroundStyle(
                        selected ? surface : pink
                    )
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 44)
                    .background(
                        selected ? pink : rowColor,
                        in: RoundedRectangle(cornerRadius: 14)
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(pink, lineWidth: 1)
                    }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(dayNames[index])
            .accessibilityAddTraits(
                selected ? .isSelected : []
            )
        }
    }

    private var reminderSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel(String(localized: "وقت التذكير"))

            HStack(spacing: 12) {
                Button {
                    nameFocused = false
                    showTimePicker = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "bell")
                            .font(.system(size: 20))
                            .foregroundStyle(pink)

                        Text(
                            reminderTime,
                            format: .dateTime.hour().minute()
                        )
                        .scaledFont(size: 15)

                        Spacer()
                    }
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 56)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("اختيار وقت التذكير")

                Toggle("تفعيل التذكير", isOn: $reminderEnabled)
                    .labelsHidden()
                    .tint(pink)
                    .scaleEffect(0.85)
                    .fixedSize()
            }
            .padding(.horizontal, 14)
            .background(
                rowColor,
                in: RoundedRectangle(cornerRadius: 18)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 18)
                    .stroke(borderColor, lineWidth: 1)
            }
        }
    }

    private var dailyGoalSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel(String(localized: "عدد المرات في اليوم"))

            // The value itself opens a wheel, like the duration (Lamis, 2026-12-12: easier than + / −).
            Button {
                pendingDailyGoal = dailyGoal
                showDailyGoalPicker = true
            } label: {
                HStack(spacing: 6) {
                    Text(timesText(dailyGoal))
                        .scaledFont(size: 17, weight: .bold)
                        .monospacedDigit()
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppTheme.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .frame(minHeight: 56)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(String(localized: "عدد المرات: \(timesText(dailyGoal))"))
            .accessibilityHint("اختيار عدد المرات من قائمة")
            .padding(.horizontal, 14)
            .background(
                rowColor,
                in: RoundedRectangle(cornerRadius: 18)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 18)
                    .stroke(borderColor, lineWidth: 1)
            }
        }
    }

    // Times a day on a wheel, like the duration: the same values as before (1–50).
    private var dailyGoalPickerSheet: some View {
        VStack(spacing: 12) {
            Text("عدد المرات في اليوم")
                .scaledFont(size: 20, weight: .bold)
                .padding(.top, 24)

            Picker(String(localized: "عدد المرات في اليوم"), selection: $pendingDailyGoal) {
                ForEach(Array(dailyGoalRange), id: \.self) { times in
                    Text(timesText(times)).tag(times)
                }
            }
            .pickerStyle(.wheel)
            .labelsHidden()
            .frame(maxWidth: .infinity)

            Button {
                dailyGoal = pendingDailyGoal
                showDailyGoalPicker = false
            } label: {
                Text("تم")
                    .scaledFont(size: 17, weight: .bold)
                    .foregroundStyle(surface)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 50)
                    .background(pink, in: Capsule())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 24)
            .padding(.bottom, 20)
        }
        .presentationDetents(sheetDetents)
        .presentationDragIndicator(.visible)
        .presentationBackground(rowColor)
        .environment(\.layoutDirection, appLayoutDirection)
    }

    private var durationSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel(String(localized: "المدة (أنت تحددها)"))

            HStack {
                Button {
                    duration = min(duration + 1, durationRange.upperBound)
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(surface)
                        .frame(width: 40, height: 40)
                        .background(pink, in: Circle())
                }
                .accessibilityLabel("زيادة المدة يومًا")

                Spacer()

                // Tap the number to pick it on a wheel
                Button {
                    pendingDuration = duration
                    showDurationPicker = true
                } label: {
                    HStack(spacing: 6) {
                        Text(daysText(duration))
                            .scaledFont(size: 17, weight: .bold)
                            .monospacedDigit()
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                    .environment(\.layoutDirection, appLayoutDirection)   // number, then the wheel icon
                }
                .accessibilityLabel(String(localized: "المدة: \(daysText(duration))"))
                .accessibilityHint("اختيار المدة من قائمة")

                Spacer()

                Button {
                    duration = max(durationRange.lowerBound, duration - 1)
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 20, weight: .bold))
                        .frame(width: 40, height: 40)
                        .overlay {
                            Circle().stroke(pink, lineWidth: 1)
                        }
                }
                .disabled(duration == 1)
                .opacity(duration == 1 ? 0.4 : 1)
                .accessibilityLabel("تقليل المدة يومًا")
            }
            .buttonStyle(.plain)
            // + on the right and − on the left in both languages (the Arabic design and the
            // usual English stepper); the buttons are listed + first, so the row is laid out RTL.
            .environment(\.layoutDirection, .rightToLeft)
            .padding(.horizontal, 14)
            .frame(minHeight: 56)
            .background(
                rowColor,
                in: RoundedRectangle(cornerRadius: 18)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 18)
                    .stroke(borderColor, lineWidth: 1)
            }
        }
    }

    // The duration on a wheel, like the reminder time: every valid value (1–365 days).
    private var durationPickerSheet: some View {
        VStack(spacing: 12) {
            Text("المدة")
                .scaledFont(size: 20, weight: .bold)
                .padding(.top, 24)

            Picker(String(localized: "المدة"), selection: $pendingDuration) {
                ForEach(Array(durationRange), id: \.self) { days in
                    Text(daysText(days)).tag(days)
                }
            }
            .pickerStyle(.wheel)
            .labelsHidden()
            .frame(maxWidth: .infinity)

            Button {
                duration = pendingDuration
                showDurationPicker = false
            } label: {
                Text("تم")
                    .scaledFont(size: 17, weight: .bold)
                    .foregroundStyle(surface)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 50)
                    .background(pink, in: Capsule())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 24)
            .padding(.bottom, 20)
        }
        .presentationDetents(sheetDetents)
        .presentationDragIndicator(.visible)
        .presentationBackground(rowColor)
        .environment(\.layoutDirection, appLayoutDirection)
    }

    // Days. Arabic: يوم واحد، يومين، ٣ أيام … ١٠ أيام، then ١١ يوم … English: 1 day, N days.
    private func daysText(_ n: Int) -> String {
        guard appUsesArabic else { return n == 1 ? "1 day" : "\(n) days" }
        switch n {
        case 1: return "يوم واحد"
        case 2: return "يومين"
        case 3...10: return "\(arabicNumber(n)) أيام"
        default: return "\(arabicNumber(n)) يوم"
        }
    }

    private var timePickerSheet: some View {
        VStack(spacing: 12) {
            Text("وقت التذكير")
                .scaledFont(size: 20, weight: .bold)
                .padding(.top, 24)

            // Hours on the left and minutes on the right in both languages
            // (Lamis/TimeWheelPicker.swift); digits and ص/م follow the app's language.
            TimeWheelPicker(selection: $reminderTime)
                .frame(maxWidth: .infinity)
                .frame(height: 216)
                .accessibilityLabel(String(localized: "وقت التذكير"))

            Button {
                showTimePicker = false
            } label: {
                Text("تم")
                    .scaledFont(size: 17, weight: .bold)
                    .foregroundStyle(surface)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 50)
                    .background(pink, in: Capsule())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 24)
            .padding(.bottom, 20)
        }
        .presentationDetents(sheetDetents)
        .presentationDragIndicator(.visible)
        .presentationBackground(rowColor)
    }

    // The two wheel sheets: 350 pt as before; full height at accessibility text sizes,
    // where the bigger title and "Done" wouldn't fit in 350 pt.
    private var sheetDetents: Set<PresentationDetent> {
        dynamicTypeSize.isAccessibilitySize ? [.large] : [.height(350)]
    }

    private func sectionLabel(_ title: String) -> some View {
        Text(title)
            .scaledFont(size: 14, weight: .semibold)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func arabicNumber(_ value: Int) -> String {
        let formatter = NumberFormatter()
        // أرقام عربية بالعربي، وأرقام إنجليزية بالإنجليزي
        formatter.locale = appLocale
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = false
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }

    // Times per day. Arabic: مرة واحدة، مرتين، ثلاث مرات … عشر مرات، then ١١ مرة، ٢٠ مرة …
    // (from 11 the noun is singular). English: 1 time, 2 times.
    private func timesText(_ n: Int) -> String {
        guard appUsesArabic else { return n == 1 ? "1 time" : "\(n) times" }
        let words = [1: "مرة واحدة", 2: "مرتين", 3: "ثلاث مرات", 4: "أربع مرات", 5: "خمس مرات",
                     6: "ست مرات", 7: "سبع مرات", 8: "ثماني مرات", 9: "تسع مرات", 10: "عشر مرات"]
        return words[n] ?? "\(arabicNumber(n)) مرة"
    }

    // Saving with the reminder on: if iOS hasn't asked yet (and "Not now" wasn't chosen before),
    // Nujaima explains first, and the habit is saved when that closes (allowed or not).
    private func requestSave() {
        guard canSave, !didAddHabit else { return }
        guard reminderEnabled else { saveHabit(); return }
        Task {
            let status = await NotificationExplanation.currentStatus()
            if NotificationExplanation.shouldAsk(status: status, wantsNotifications: true,
                                                 declined: NotificationExplanation.declined) {
                nameFocused = false
                savesAfterExplanation = true
                isExplainingNotifications = true
            } else {
                saveHabit()
            }
        }
    }

    private func saveHabit() {
        guard canSave else { return }
        nameFocused = false

        let name = habitName.trimmingCharacters(in: .whitespacesAndNewlines)

        if var habit = editing {
            // التعديل يحافظ على التقدم ويغيّر الإعدادات فقط.
            habit.name = name
            habit.icon = selectedIcon
            habit.days = selectedDays
            habit.reminderEnabled = reminderEnabled
            habit.reminderTime = reminderTime
            habit.durationDays = duration
            habit.dailyGoal = dailyGoal
            store.update(habit)
            dismiss()
        } else {
            guard !didAddHabit else { return }
            didAddHabit = true
            store.add(Habit(
                name: name,
                icon: selectedIcon,
                days: selectedDays,
                reminderEnabled: reminderEnabled,
                reminderTime: reminderTime,
                durationDays: duration,
                dailyGoal: dailyGoal,
                constellationIndex: selectedStar
            ))
            // As in the original flow: the saved message, also after the first habit (its «تمام»
            // finishes onboarding).
            showSavedMessage = true
        }
    }
}

#Preview {
    AddHabitView()
        .environment(HabitStore.preview)
}
