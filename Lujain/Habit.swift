import SwiftUI

// One row on the home dashboard. Built from the shared HabitStore habit.
struct DashboardHabit: Identifiable, Equatable {
    let id: String
    var title: String
    var points: Int = 5
    var isDone: Bool = false
    // Only today's completion can change; past days are read-only, future days can't be done.
    var isEditable: Bool = true
    var isFuture: Bool = false
}

struct HabitsSection: View {
    let habits: [DashboardHabit]
    // «عاداتك اليوم» on today; Home passes the selected day's name on other days.
    var title: String? = String(localized: "عاداتك اليوم")
    var note: String? = nil
    var onToggle: (DashboardHabit) -> Void = { _ in }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let title {
                Text(title)
                    // Same size by default, grows with the text size (Lamis/ScaledFont.swift).
                    .scaledFont(size: 20, weight: .bold)
                    .foregroundStyle(AppTheme.text)
                    .padding(.horizontal, 4)
            }

            if let note {
                Text(note)
                    .font(.footnote)
                    .foregroundStyle(AppTheme.text.opacity(0.6))
                    .padding(.horizontal, 4)
            }

            ForEach(habits) { habit in
                DashboardHabitRow(habit: habit) {
                    onToggle(habit)
                }
                // The whole card (checkbox, title, points, background) moves as one unit when
                // a completed habit slides below the unfinished ones (Lamis/HomeHabitOrder.swift).
                .geometryGroup()
            }
        }
        .padding(.horizontal, 20)
    }
}

struct DashboardHabitRow: View {
    let habit: DashboardHabit
    var action: () -> Void

    private let rowColor = AppTheme.surface
    private let accent = AppTheme.accent

    var body: some View {
        Button {
            withAnimation(.spring(duration: 0.3)) {
                action()
            }
        } label: {
            HStack(spacing: 12) {
                HabitCheckbox(isOn: habit.isDone, isEnabled: habit.isEditable)

                Text(habit.title)
                    .scaledFont(size: 16, weight: .medium)
                    .foregroundStyle(AppTheme.text.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)   // wraps instead of clipping

                Spacer()

                PointsBadge(points: habit.points, isDone: habit.isDone)
            }
            .padding(.horizontal, 18)
            // 64 points as before; taller when larger text needs it (Dynamic Type).
            .padding(.vertical, 10)
            .frame(minHeight: 64)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(rowColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(AppTheme.text.opacity(0.12), lineWidth: 1)
            )
            .overlay(alignment: .trailing) {
                Capsule()
                    .fill(accent)
                    .frame(width: 3, height: 40)
                    .padding(.trailing, 2)
            }
        }
        .buttonStyle(.plain)
        .disabled(!habit.isEditable)
        .opacity(habit.isFuture ? 0.55 : 1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(habit.title)
        .accessibilityValue(habit.isDone ? String(localized: "منجزة، +\(habit.points) نقاط") : String(localized: "غير منجزة"))
        .accessibilityAddTraits(.isToggle)
        .accessibilityHint(habit.isEditable ? byGender(male: String(localized: "اضغط لتسجيل إنجاز اليوم أو إلغائه"), female: String(localized: "اضغطي لتسجيل إنجاز اليوم أو إلغائه")) : byGender(male: String(localized: "تقدر تعدل إنجاز اليوم بس"), female: String(localized: "تقدرين تعدلين إنجاز اليوم بس")))
    }
}

// مربع الإنجاز: يتعبّى بالوردي مع علامة صح عند إنجاز العادة.
struct HabitCheckbox: View {
    let isOn: Bool
    var isEnabled = true

    private let accent = AppTheme.accent

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(isOn ? accent : Color.clear)
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(accent.opacity(isEnabled || isOn ? 1 : 0.45), lineWidth: 2)
            if isOn {
                Image(systemName: "checkmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Theme.bg)
            }
        }
        .frame(width: 28, height: 28)
        .frame(minWidth: 44, minHeight: 44)   // comfortable tap area
    }
}

struct PointsBadge: View {
    let points: Int
    let isDone: Bool

    var body: some View {
        HStack(spacing: 4) {
            if isDone {
                Image(systemName: "checkmark")
                    .scaledFont(size: 11, weight: .bold)
            }

            Text("+\(points)")
                .scaledFont(size: 13, weight: .bold)
        }
        .foregroundStyle(Color(red: 0x8C / 255, green: 0x33 / 255, blue: 0x8C / 255))
        .padding(.horizontal, 14)
        .padding(.vertical, 7)
        .background(
            Capsule().fill(
                isDone
                ? AppTheme.onSkyAccent
                : AppTheme.onSky
            )
        )
    }
}
