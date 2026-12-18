//
//  StreakCard.swift
//  Wahj
//
//  After a missed day (agreed with Lamis, 2026-12-17): a small centered card instead of the
//  full-screen missed page. No list of missed habits and no count; one warm line, "Continue",
//  and the monthly restore, which asks before it's used. Shown once per miss; Home's streak
//  opens it again while the restore can still be used (Lamis/HabitStore.swift).
//

import SwiftUI

struct StreakCard: View {
    var canRestore: Bool
    // The missed day the restore brings back (for the confirmation).
    var restoreDay: Date?
    var onContinue: () -> Void
    var onRestore: () -> Void

    @State private var isConfirmingRestore = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .accessibilityHidden(true)

            VStack(spacing: 14) {
                // Nujaima, a little sad (still, no animation); decorative for VoiceOver.
                Image("sad_star")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 64, height: 64)
                    .accessibilityHidden(true)

                Text("نجمتك باقي هنا")
                    .font(.title2.bold())
                    .foregroundStyle(AppTheme.text)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)

                Text(byGender(male: String(localized: "فاتك يوم، وكل يوم جديد فرصة تضوي فيها."),
                              female: String(localized: "فاتك يوم، وكل يوم جديد فرصة تضوين فيها.")))
                    .font(.body)
                    .foregroundStyle(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                Button(action: onContinue) {
                    Text("متابعة").bold()
                        .foregroundStyle(AppTheme.onAccent)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 52)
                        .background(AppTheme.accent, in: Capsule())
                }
                .buttonStyle(.plain)
                .padding(.top, 6)

                if canRestore {
                    Button { isConfirmingRestore = true } label: {
                        Text(byGender(male: String(localized: "رجّع الستريك"), female: String(localized: "رجّعي الستريك")))
                            .font(.headline)
                            .foregroundStyle(AppTheme.gold)
                            .frame(maxWidth: .infinity)
                            .frame(minHeight: 44)
                    }
                    .buttonStyle(.plain)

                    Text(byGender(male: String(localized: "تقدر ترجّع الستريك مرة وحدة في الشهر."),
                                  female: String(localized: "تقدرين ترجّعين الستريك مرة وحدة في الشهر.")))
                        .font(.footnote)
                        .foregroundStyle(AppTheme.textSecondary)
                        .multilineTextAlignment(.center)
                } else {
                    // Already used this month: said once, without a button that can't work.
                    Text("استخدمت فرصة هذا الشهر، وترجع لك أول الشهر الجاي.")
                        .font(.footnote)
                        .foregroundStyle(AppTheme.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.top, 4)
                }
            }
            .padding(24)
            .frame(maxWidth: 360)
            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).stroke(AppTheme.border, lineWidth: 1))
            .padding(.horizontal, 28)
            .accessibilityElement(children: .contain)
            .accessibilityAddTraits(.isModal)
        }
        .environment(\.layoutDirection, appLayoutDirection)
        // Asked before the monthly chance is used.
        .alert(byGender(male: String(localized: "ترجّع الستريك؟"), female: String(localized: "ترجّعين الستريك؟")),
               isPresented: $isConfirmingRestore) {
            Button(byGender(male: String(localized: "رجّع الستريك"), female: String(localized: "رجّعي الستريك")), action: onRestore)
            Button("إلغاء", role: .cancel) { }
        } message: {
            if let restoreDay {
                Text("يرجّع يوم \(restoreDay.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(appLocale))) لكل عاداتك، ويبقى الستريك.")
            } else {
                Text(byGender(male: String(localized: "تقدر ترجّع الستريك مرة وحدة في الشهر."),
                              female: String(localized: "تقدرين ترجّعين الستريك مرة وحدة في الشهر.")))
            }
        }
    }
}

#Preview("Restore available") {
    StreakCard(canRestore: true, restoreDay: .now.addingTimeInterval(-86_400), onContinue: {}, onRestore: {})
        .background { StarryBackground() }
}

#Preview("Used this month") {
    StreakCard(canRestore: false, restoreDay: nil, onContinue: {}, onRestore: {})
        .background { StarryBackground() }
}
