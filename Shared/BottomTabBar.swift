import SwiftUI

struct BottomTabBar: View {
    let items: [(title: String, icon: String)] = [
        (String(localized: "الرئيسية"), "tab_home"),
        (String(localized: "عاداتي"), "tab_habits"),
        (String(localized: "سمائي"), "tab_stars"),   // the same name as the page it opens (MySkyView)
        (String(localized: "أصدقائي"), "tab_friends")
    ]
    @Binding var selected: Int
    
    var body: some View {
        HStack {
            ForEach(items.indices, id: \.self) { i in
                VStack(spacing: 4) {
                    Image(items[i].icon)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 26, height: 26)
                    Text(items[i].title).font(.caption2)
                        // Grows with the text size up to XXXL, the largest size at which every
                        // label still fits on one line in Arabic and in English (a quarter of the
                        // bar each); at accessibility sizes, press and hold shows it large instead.
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                }
                // التبويب المحدد: خلفية بنفسجي أفتح وأيقونة ونص بالوردي.
                .foregroundStyle(selected == i ? AppTheme.accent : AppTheme.text)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(selected == i ? Theme.tabActive : Color.clear, in: Capsule())
                .contentShape(Capsule())   // the whole tab is tappable, not only the icon and text
                .onTapGesture { select(i) }
                // VoiceOver: one button per tab (its title, "1 of 4", selected), not icon + text.
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(items[i].title)
                .accessibilityValue(Self.position(i, of: items.count))
                .accessibilityAddTraits(selected == i ? [.isButton, .isSelected] : .isButton)
                .accessibilityAction { select(i) }
                // Large Content Viewer: the tab's icon and title, large, while pressing and holding.
                .accessibilityShowsLargeContentViewer {
                    Image(items[i].icon).renderingMode(.template)
                    Text(items[i].title)
                }
            }
        }
        .padding(6)
        .background(Theme.card, in: Capsule())
        .overlay(Capsule().stroke(Theme.border, lineWidth: 1))
    }

    // The same for a tap and for VoiceOver's activate.
    private func select(_ index: Int) {
        selected = index
    }

    // "١ من ٤" / "1 of 4", read by VoiceOver after the tab's title.
    static func position(_ index: Int, of count: Int) -> String {
        String(localized: "\(arabicNumber(index + 1)) من \(arabicNumber(count))")
    }
}
