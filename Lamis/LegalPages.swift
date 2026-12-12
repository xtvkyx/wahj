//
//  LegalPages.swift
//  Wahj
//
//  Privacy Policy and Terms of Use as pages inside Wahj, opened from Settings → عن وهج. Each is
//  written in Arabic (formal Modern Standard Arabic, without diacritics) and in English, and only
//  the app's language is shown. The privacy text follows what the app actually does (the same
//  facts as the unpublished draft in netlify/drafts/privacy.html). Approved by Lamis, 2026-12-12.
//  The support email is a markdown mailto link, so it can be tapped.
//

import SwiftUI

enum LegalDocument {
    case privacy, terms

    var title: String {
        switch self {
        case .privacy: String(localized: "سياسة الخصوصية")
        case .terms: String(localized: "شروط الاستخدام")
        }
    }

    // Shown under the title.
    var lastUpdated: String {
        appUsesArabic ? "آخر تحديث: ١٢ ديسمبر ٢٠٢٦" : "Last updated: December 12, 2026"
    }

    // (heading, paragraphs). Kept here instead of the string catalog: long legal text is
    // reviewed as a whole, in each language.
    var sections: [(heading: String, paragraphs: [String])] {
        switch (self, appUsesArabic) {
        case (.privacy, true): Self.privacyArabic
        case (.privacy, false): Self.privacyEnglish
        case (.terms, true): Self.termsArabic
        case (.terms, false): Self.termsEnglish
        }
    }

    private static let privacyArabic: [(heading: String, paragraphs: [String])] = [
        ("١. مقدمة", [
            "وهج تطبيق لبناء العادات اليومية وتتبعها، منفردا أو مع الأصدقاء. توضح هذه السياسة المعلومات التي يتعامل معها التطبيق، وأين تحفظ، ومن يطلع عليها، وكيف تحذف. لا يعرض وهج إعلانات، ولا يستخدم أدوات تتبع أو تحليل، ولا يبيع أي بيانات."
        ]),
        ("٢. الحساب والمعلومات المستلمة من Apple", [
            "عند تسجيل الدخول بحساب Apple، يتلقى وهج من Apple معرفا خاصا بالتطبيق يربط البيانات بالحساب، والاسم الأول إذا اختار المستخدم مشاركته. لا يطلب وهج البريد الإلكتروني. ويمكن تغيير الاسم من الإعدادات، كما يمكن استخدام التطبيق دون حساب."
        ]),
        ("٣. البيانات الشخصية وأماكن حفظها", [
            "تحفظ العادات والإنجازات والنقاط والنجوم والاسم والإعدادات على الجهاز وفي قاعدة البيانات الخاصة بالمستخدم في iCloud، ولا يستطيع فريق وهج الاطلاع عليها. أما المظهر واللغة وطريقة المخاطبة (ذكر أو أنثى) فتبقى على الجهاز فقط، ولا ترسل إلى أي جهة."
        ]),
        ("٤. الرحلات المشتركة", [
            "عند بدء رحلة مع الأصدقاء أو الانضمام إليها، يطلع أعضاء الرحلة على: الاسم، والعادة المشتركة (اسمها وأيقونتها وأيامها) والنجمة التي يكملونها، والسلسلة في هذه الرحلة، والأيام التي أنجزت فيها العادة ووقت إنجازها، ورسائل التشجيع المرسلة إليهم. ولا تشارك العادات الأخرى إطلاقا.",
            "تحفظ بيانات الرحلة في حساب iCloud الخاص بكل عضو، ويستطيع بقية الأعضاء عرضها دون تعديلها."
        ]),
        ("٥. رموز الدعوة وقاعدة البيانات العامة", [
            "لكل دعوة، يحفظ في قاعدة بيانات iCloud العامة الخاصة بوهج: اسم صاحب الدعوة، والعادة المشتركة (اسمها وأيقونتها وأيامها)، والنجمة، وتاريخ انتهاء الدعوة، وحالة إلغائها. كما يحفظ لكل عضو رابط إلى بيانات رحلته.",
            "يستطيع كل من يملك رمز دعوة فعالا الاطلاع على تفاصيل الدعوة، ومن خلال روابط الرحلة على أسماء الأعضاء وسلاسلهم والأيام التي أنجزوا فيها العادة؛ لذا ينصح بمشاركة الرمز مع المدعوين فقط. ويستطيع فريق وهج الاطلاع على هذه القاعدة عبر أدوات Apple للمطورين، ولا يستخدمها إلا لتشغيل التطبيق.",
            "لا يمكن الانضمام بدعوة ملغاة أو منتهية، وتحذف من القاعدة العامة عند فتح صاحبها للتطبيق."
        ]),
        ("٦. التذكيرات والإشعارات", [
            "تجدول التذكيرات على الجهاز نفسه، وتصل إشعارات التشجيع من الأصدقاء عبر iCloud."
        ]),
        ("٧. خادم وهج (Netlify)", [
            "يستضيف Netlify صفحة الدعوة على الويب، وهي خالية من أدوات التتبع وملفات تعريف الارتباط، وقد يحتفظ مزود الاستضافة بسجلات تقنية اعتيادية مثل عنوان IP. وعند حذف الحساب، يستقبل خادم وهج على Netlify رمزا لمرة واحدة من Apple لإيقاف تسجيل الدخول بحساب Apple في وهج، دون أن يحفظ الرمز أو يسجله."
        ]),
        ("٨. حذف الحساب", [
            "من الإعدادات ← حذف الحساب، تحذف من الجهاز ومن iCloud: العادات والإنجازات والنقاط والنجوم والاسم والإعدادات، وبيانات الرحلات (التقدم والدعوات ورسائل التشجيع المرسلة، وسجلات الدعوات والروابط في القاعدة العامة). ويخرج الحساب من الرحلات التي انضم إليها، وتحذف التذكيرات والنسخ الاحتياطية المحلية على الجهاز.",
            "ولا تحذف بيانات الأعضاء الآخرين المحفوظة في حساباتهم: تقدمهم، ورسائل التشجيع التي أرسلوها، ونسختهم من تفاصيل العادة المشتركة."
        ]),
        ("٩. التحديثات والتواصل", [
            "عند تعديل هذه السياسة يحدث تاريخ آخر تحديث أعلاه. وللتواصل: من الإعدادات ← تواصل معنا، أو عبر البريد [wahj.support@gmail.com](mailto:wahj.support@gmail.com)."
        ])
    ]

    private static let privacyEnglish: [(heading: String, paragraphs: [String])] = [
        ("1. Introduction", [
            "Wahj is an app for building and tracking daily habits, alone or with friends. This policy explains what information the app handles, where it's stored, who can see it and how it's deleted. Wahj shows no ads, uses no tracking or analytics tools, and never sells data."
        ]),
        ("2. Your account and information from Apple", [
            "When you sign in with Apple, Wahj receives an identifier unique to Wahj that links your data to your account, plus your first name if you choose to share it. Wahj doesn't ask for your email. You can change your name in Settings, and you can use Wahj without an account."
        ]),
        ("3. Personal data and where it's stored", [
            "Your habits, completions, points, stars, name and settings are stored on your device and in your private iCloud database; the Wahj team can't see them. Your appearance, language and form of address (male or female) stay on your device only and aren't sent anywhere."
        ]),
        ("4. Shared journeys", [
            "When you start or join a journey with friends, its members can see: your name, the shared habit (its name, icon and days) and the star you're completing together, your streak in that journey, the days you did the habit and when, and the encouragement you send them. Your other habits are never shared.",
            "Journey data is stored in each member's own iCloud account. Other members can view it but can't change it."
        ]),
        ("5. Invite codes and the public database", [
            "For each invite, Wahj's public iCloud database stores the sender's name, the shared habit (its name, icon and days), the star, the invite's expiry date and whether it was cancelled. It also stores, for each member, a link to their journey data.",
            "Anyone with an active invite code can see the invite's details and, through the journey's links, the members' names, streaks and the days they did the habit. So only share a code with the people you're inviting. The Wahj team can see this database through Apple's developer tools and uses it only to run the app.",
            "Cancelled or expired invites can't be used to join, and they're removed from the public database when their sender next opens Wahj."
        ]),
        ("6. Reminders and notifications", [
            "Reminders are scheduled on your device. Encouragement notifications from friends arrive through iCloud."
        ]),
        ("7. Wahj's server (Netlify)", [
            "Netlify hosts the invite web page, which has no tracking tools and no cookies; the hosting provider may keep standard technical logs such as IP addresses. When you delete your account, Wahj's server on Netlify receives a one-time code from Apple to stop Sign in with Apple for Wahj. The server doesn't store or log this code."
        ]),
        ("8. Deleting your account", [
            "Settings → Delete Account deletes from your device and iCloud: your habits, completions, points, stars, name and settings, and your journey data (your progress, invites, the encouragement you sent, and your invite and link records in the public database). It also removes you from journeys you joined and deletes your reminders and local backups on your device.",
            "Other members' data stored in their own accounts isn't deleted: their progress, the encouragement they sent, and their copy of the shared habit's details."
        ]),
        ("9. Changes and contact", [
            "If this policy changes, the date above is updated. To contact us, use Settings → Contact Us or email [wahj.support@gmail.com](mailto:wahj.support@gmail.com)."
        ])
    ]

    private static let termsArabic: [(heading: String, paragraphs: [String])] = [
        ("١. القبول", [
            "باستخدام وهج يوافق المستخدم على هذه الشروط وعلى سياسة الخصوصية المتاحة داخل التطبيق."
        ]),
        ("٢. ما يقدمه وهج", [
            "وهج أداة لبناء العادات اليومية وتتبع التقدم فيها، منفردا أو مع الأصدقاء، ولا يقدم أي استشارة طبية أو نفسية أو مهنية."
        ]),
        ("٣. الحساب", [
            "يمكن استخدام وهج بحساب Apple أو دون حساب، والمستخدم مسؤول عن حماية جهازه وحسابه. ويمكن حذف الحساب في أي وقت من الإعدادات ← حذف الحساب."
        ]),
        ("٤. الاستخدام المقبول والمحتوى المشترك", [
            "يظهر الاسم وأسماء العادات المشتركة لأعضاء الرحلة، لذا يجب ألا تتضمن محتوى مسيئا أو مخالفا للأنظمة. ولا يجوز محاولة تعطيل وهج أو خدماته، أو الوصول إلى بيانات مستخدمين آخرين دون إذنهم، أو استخدام الدعوات لإزعاج الآخرين."
        ]),
        ("٥. توفر الخدمة", [
            "يعتمد وهج على iCloud والاتصال بالإنترنت لمزامنة البيانات وميزة الأصدقاء، وقد تتأخر المزامنة أو تتوقف مؤقتا. وقد نطور التطبيق ونغير مزاياه مع الوقت."
        ]),
        ("٦. شروط App Store", [
            "يخضع تنزيل وهج واستخدامه أيضا لاتفاقية ترخيص المستخدم النهائي القياسية من Apple."
        ]),
        ("٧. التعديلات والتواصل", [
            "قد نعدل هذه الشروط ونحدث تاريخ آخر تحديث أعلاه، ويعد الاستمرار في استخدام وهج بعد التعديل قبولا له. وللتواصل: من الإعدادات ← تواصل معنا، أو عبر البريد [wahj.support@gmail.com](mailto:wahj.support@gmail.com)."
        ])
    ]

    private static let termsEnglish: [(heading: String, paragraphs: [String])] = [
        ("1. Acceptance", [
            "By using Wahj, you agree to these terms and to the Privacy Policy available in the app."
        ]),
        ("2. What Wahj provides", [
            "Wahj is a tool for building daily habits and tracking your progress, alone or with friends. It doesn't provide medical, psychological or professional advice."
        ]),
        ("3. Your account", [
            "You can use Wahj with your Apple Account or without an account. You're responsible for keeping your device and account secure. You can delete your account at any time from Settings → Delete Account."
        ]),
        ("4. Acceptable use and shared content", [
            "Your name and the names of shared habits are visible to journey members, so they mustn't be offensive or unlawful. Don't try to disrupt Wahj or its services, access other users' data without their permission, or use invites to bother others."
        ]),
        ("5. Service availability", [
            "Wahj relies on iCloud and an internet connection for syncing and Friends, so syncing may sometimes be delayed or briefly unavailable. We may improve Wahj and change its features over time."
        ]),
        ("6. App Store terms", [
            "Downloading and using Wahj is also subject to Apple's standard Licensed Application End User License Agreement."
        ]),
        ("7. Changes and contact", [
            "We may update these terms and the date above. Continuing to use Wahj after an update means you accept it. To contact us, use Settings → Contact Us or email [wahj.support@gmail.com](mailto:wahj.support@gmail.com)."
        ])
    ]
}

// One legal document as a page: the same back button, background and cards as Settings.
struct LegalPageView: View {
    let document: LegalDocument
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack(spacing: 12) {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.backward")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(AppTheme.accent)
                            .frame(width: 44, height: 44)
                            .background(WahjGlass(shape: Circle()))
                    }
                    .accessibilityLabel(String(localized: "رجوع"))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(document.title)
                            .font(.title).bold()
                            .foregroundStyle(Theme.text)
                        Text(document.lastUpdated)
                            .font(.footnote)
                            .foregroundStyle(Theme.text.opacity(0.6))
                    }
                    Spacer()
                }

                ForEach(Array(document.sections.enumerated()), id: \.offset) { _, section in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(section.heading)
                            .font(.headline)
                            .foregroundStyle(Theme.text)
                            .accessibilityAddTraits(.isHeader)
                        ForEach(Array(section.paragraphs.enumerated()), id: \.offset) { _, paragraph in
                            // Markdown, so the support email is a tappable mailto link.
                            Text((try? AttributedString(markdown: paragraph)) ?? AttributedString(paragraph))
                                .font(.body)
                                .tint(AppTheme.accent)
                                .foregroundStyle(Theme.text.opacity(0.85))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(Theme.card, in: RoundedRectangle(cornerRadius: 24))
                    .overlay(RoundedRectangle(cornerRadius: 24).stroke(Theme.border, lineWidth: 1))
                }
            }
            .padding()
        }
        .scrollIndicators(.hidden)
        .background { StarryBackground() }
        .toolbar(.hidden, for: .navigationBar)
        .environment(\.layoutDirection, appLayoutDirection)
    }
}
