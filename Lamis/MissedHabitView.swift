import SwiftUI

// Missed Habit screen: shown when the user misses a day.
// It reassures them (their star is still alive) and offers two choices:
// use the monthly "streak saver" or start a brand new streak.
struct MissedHabitView: View {
    // Each missed habit's name, shown one per line (never joined into one sentence, so
    // Arabic and English names don't run together).
    var habitNames: [String] = []
    var canUseSaver = true
    // The missed calendar day the saver restores (for all habits due on it).
    var restoreDate: Date? = nil
    var onUseSaver: () -> Void = {}
    var onRestart: () -> Void = {}
    var onClose: () -> Void = {}

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Spacer()
                Button {
                    onClose()
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.headline)
                        .foregroundStyle(Theme.pink)
                        .frame(width: 44, height: 44)
                        .background(Theme.card, in: Circle())
                        .overlay(Circle().stroke(Theme.pink.opacity(0.6), lineWidth: 1))
                }
                .accessibilityLabel("إغلاق")
            }
            Spacer()

            // Sad Najima in the same orbit as everywhere else (Phase 4): she breathes and moves
            // along it (Wahj/SpaceBackground.swift). The orbit gives way first when the text
            // needs room, so the title, note and names are never cut off.
            GeometryReader { geo in
                StarOrbit {
                    AnimatedStar(imageName: "sad_star", size: 190)
                }
                .environment(\.layoutDirection, .leftToRight)
                .scaleEffect(min(geo.size.width / 310, geo.size.height / 280, 1))
                .frame(width: geo.size.width, height: geo.size.height)
            }
            .frame(maxWidth: 310, maxHeight: 280)
            .aspectRatio(310 / 280, contentMode: .fit)
            .layoutPriority(-1)
            .accessibilityHidden(true)

            VStack(spacing: 8) {
                Text(missedHabitsTitle(habitNames.count))
                    .font(.system(size: 32, weight: .bold))
                    .foregroundStyle(AppTheme.text)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                Text("ولا يهمك! نجمتك ما انطفت. لك مرة كل شهر ترجع الستريك")
                    .font(.body)
                    .foregroundStyle(AppTheme.text.opacity(0.75))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                // The missed habits as clouded stars: dim, not red, still part of the sky.
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(Array(habitNames.enumerated()), id: \.offset) { _, name in
                        HStack(spacing: 10) {
                            Image(systemName: "sparkle")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(AppTheme.textSecondary.opacity(0.55))
                                .accessibilityHidden(true)
                            Text(name)
                                .font(.headline)
                                .foregroundStyle(AppTheme.text)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .background(AppTheme.surface.opacity(0.6), in: RoundedRectangle(cornerRadius: 18))
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(AppTheme.border.opacity(0.6), lineWidth: 1))
                .padding(.top, 4)
            }
            .padding(.top, 8)

            VStack(spacing: 10) {
                // The monthly restore lights the clouded day again.
                ActionButton(title: byGender(male: String(localized: "استخدم فرصة الشهر"), female: String(localized: "استخدمي فرصة الشهر")), icon: "sparkles", isPrimary: true) {
                    onUseSaver()
                    dismiss()
                }
                .disabled(!canUseSaver)
                .opacity(canUseSaver ? 1 : 0.5)
                // Which day the saver restores, for every habit due on it
                if canUseSaver, let restoreDate {
                    Text("يرجّع يوم \(restoreDate.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(appLocale))) لكل عاداتك، ويبقى الستريك.")
                        .font(.footnote)
                        .foregroundStyle(AppTheme.textSecondary)
                        .multilineTextAlignment(.center)
                }
                // Why the button can't be used (once per calendar month)
                if !canUseSaver {
                    Text("استخدمت فرصة هذا الشهر، وترجع لك أول الشهر الجاي.")
                        .font(.footnote)
                        .foregroundStyle(AppTheme.textSecondary)
                        .multilineTextAlignment(.center)
                }
                ActionButton(title: byGender(male: String(localized: "ابدأ سلسلة جديدة"), female: String(localized: "ابدئي سلسلة جديدة")), icon: nil, isPrimary: false) {
                    onRestart()
                    dismiss()
                }
            }
            .padding(.top, 16)

            Spacer()
        }
        .padding()
        .background { StarryBackground() }
        .environment(\.layoutDirection, appLayoutDirection)
    }
}

struct OrbitRings: View {
    let rotation: Double

    var body: some View {
        ZStack {
            Circle()
                .stroke(Theme.text.opacity(0.12), lineWidth: 1)

            Ellipse()
                .stroke(Theme.text.opacity(0.18), lineWidth: 1)
                .frame(width: 340, height: 130)
                .rotationEffect(.degrees(-12 + rotation))

            Circle()
                .fill(Theme.text.opacity(0.35))
                .frame(width: 6, height: 6)
                .offset(x: -160)
                .rotationEffect(.degrees(rotation))
        }
    }
}

// Reusable pill button (also needed on the Add Habit page: "ابدأ رحلتك")
struct ActionButton: View {
    var title: String
    var icon: String?
    var isPrimary: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon { Image(systemName: icon) }
                Text(title)
            }
            .font(.headline)
            .foregroundStyle(isPrimary ? Theme.bg : AppTheme.text)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                Capsule()
                    .fill(isPrimary ? Theme.pink : Theme.card)
                    .shadow(color: isPrimary ? AppTheme.accentShadow : .clear, radius: 0, y: 4)
            )
            .overlay(Capsule().stroke(Theme.border, lineWidth: isPrimary ? 0 : 1))
        }
    }
}

#Preview {
    MissedHabitView(habitNames: ["قراءة ١٠ صفحات", "Journaling", "مشي ٢٠ دقيقة"])
        .environment(\.layoutDirection, .rightToLeft)
        .preferredColorScheme(.dark)
}
