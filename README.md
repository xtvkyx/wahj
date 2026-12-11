 <div align="center">

<img src="docs/app-icon.png" width="140" alt="Wahj app icon">

# Wahj (وهج)

**Every habit you complete earns a star. Your stars build real constellations.**

![Swift](https://img.shields.io/badge/Swift-F05138?logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-0A84FF?logo=swift&logoColor=white)
![iOS](https://img.shields.io/badge/iOS-000000?logo=apple&logoColor=white)
![Language](https://img.shields.io/badge/Arabic-RTL-9B6BC0)

A habit-tracking iOS app with a purple space theme, in light and dark mode.  
Miss a day and your star waits for you instead of going out.

<p align="center">
  <img src="https://img.shields.io/badge/✦_IN_DEVELOPMENT-39FF14?style=for-the-badge&labelColor=101014" />
</p>

</div>

---

## Wahj App Store Readiness

*Last updated: 2026-12-11, after TestFlight build 1.0 (9) was uploaded. Wahj is **not yet ready for App Store submission**.*

| Measure | Progress | |
|---|---|---|
| **Development Progress** | `███████████████░░░░░` | **73%** |
| **App Store Readiness** | `█████████░░░░░░░░░░░` | **46%** |

How these are calculated, and the full checklists: [Readiness Checklists](#readiness-checklists).

## Contents

| Part | Sections |
|---|---|
| **1. [The App](#the-app)** | [About](#about) · [Screenshots](#screenshots) · [Features](#features) · [Privacy](#privacy) |
| **2. [Building Wahj](#building-wahj)** | [Getting Started](#getting-started) · [Tech Stack](#tech-stack) · [Project Structure](#project-structure) · [Design and Colors](#design-and-colors) |
| **3. [Development Roadmap](#development-roadmap)** | [Phases](#phases) · [Readiness Checklists](#readiness-checklists) · [Phase 2 Record](#phase-2-record) · [TestFlight](#testflight) · [Phase 3 Plan](#phase-3-plan) · [Phase 4 Plan](#phase-4-plan) · [Phase 5 Plan](#phase-5-plan) · [Future Work](#future-work) |
| **4. [Project Status and Decisions](#project-status-and-decisions)** | [Current State](#current-state) · [Decisions Already Made](#decisions-already-made) · [Pending Items](#pending-items) |
| **5. [Team](#team)** | [Original Team](#original-team) · [Current Development](#current-development) |

---

## The App

### About

**Challenge:** Help people who struggle with daily routines stay motivated and complete their daily tasks consistently.

**Our answer:** Wahj turns daily tasks into a game for young adults and busy people. Other habit apps only track habits. Wahj adds streaks, rewards and friends, so doing your habits feels rewarding and not like a chore.

### Screenshots

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/welcome.png" width="200"><br><sub><b>Welcome</b><br>Ghala</sub></td>
    <td align="center"><img src="docs/screenshots/appearance.png" width="200"><br><sub><b>Appearance</b><br>Ghala</sub></td>
    <td align="center"><img src="docs/screenshots/star-selection.png" width="200"><br><sub><b>Choose Your Star</b><br>Ghaida</sub></td>
    <td align="center"><img src="docs/screenshots/habit-intro.png" width="200"><br><sub><b>How Stars Work</b><br>Ghaida</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/lujain-home.png" width="200"><br><sub><b>Home</b><br>Lujain</sub></td>
    <td align="center"><img src="docs/screenshots/lujain-my-sky.png" width="200"><br><sub><b>My Sky</b><br>Lujain</sub></td>
    <td align="center"><img src="docs/screenshots/lujain-star-complete.png" width="200"><br><sub><b>Star Complete</b><br>Lujain</sub></td>
    <td align="center"><img src="docs/screenshots/lujain-constellation.png" width="200"><br><sub><b>Constellation</b><br>Lujain</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/My-Habits.png" width="200"><br><sub><b>My Habits</b><br>Lamis</sub></td>
    <td align="center"><img src="docs/screenshots/Add-habits.png" width="200"><br><sub><b>Add Habit</b><br>Ghaida & Lamis</sub></td>
    <td align="center"><img src="docs/screenshots/Missed-habit.png" width="200"><br><sub><b>Missed Habit</b><br>Lamis</sub></td>
    <td align="center"><img src="docs/screenshots/settings.png" width="200"><br><sub><b>Settings</b><br>Lamis</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/mays-friends.png" width="200"><br><sub><b>Friends</b><br>Mays</sub></td>
    <td align="center"><img src="docs/screenshots/mays-choose-constellation.png" width="200"><br><sub><b>Choose a Star</b><br>Mays</sub></td>
    <td align="center"><img src="docs/screenshots/zaha-friends.png" width="200"><br><sub><b>Friends Home</b><br>Zaha</sub></td>
    <td align="center"><img src="docs/screenshots/zaha-start-together.png" width="200"><br><sub><b>Start a Habit Together</b><br>Zaha</sub></td>
  </tr>
</table>

Screenshots live in `docs/screenshots/` (taken in dark mode from each screen's Xcode preview).

### Features

- Mark a habit as done once a day to earn 5 points; 100 points light up a constellation.
- Ten constellations: Little Dipper, Big Dipper, Cassiopeia, Orion, Scorpius, Draco, Suhail, Al-Thurayya, Al-Mirzam and Al-Simak. Completing one opens the next.
- Daily streaks, with one monthly restore that forgives a whole missed day across your habits.
- Create habits with an icon, days, a duration and reminders (several a day if you like).
- Do habits with friends: invite them with a link or code from the iOS share sheet, follow your shared star together and see each other's progress.
- Encourage friends once a day.
- Explore your personal sky and completed constellations in My Sky.
- Arabic (right-to-left) and English, light and dark mode, Purple and Navy themes.

### Privacy

Wahj uses Apple's platform services for its data and synchronization features.

- Personal habit information and progress are managed by the app's data storage system.
- Cloud synchronization and shared habit features use Apple's cloud infrastructure.
- Habit reminders are scheduled through local notifications.
- Shared habit information is used to support collaboration and progress between friends.

---

## Building Wahj

### Getting Started

**Requirements:** Xcode 27 or later and an iPhone or simulator running iOS 17.0 or later. iCloud sync and Friends need a device (or simulator) signed in to iCloud; signing needs an Apple Developer team with the iCloud, Sign in with Apple and Associated Domains capabilities.

```bash
git clone https://github.com/xtvkyx/wahj.git
cd wahj
git checkout app-store
```

Open `Wahj.xcodeproj` in Xcode, select an iPhone simulator or connected device, and press **Cmd + R**. Run the tests with **Cmd + U**.

### Tech Stack

- **Swift** and **SwiftUI** — the app and its interface.
- **SwiftData** — personal habits, completions and settings, synced through the user's private iCloud database (CloudKit).
- **CloudKit** — Friends: each member's shared journey zone (CloudKit sharing), invites in the public database, change notifications.
- **Sign in with Apple** — the account.
- **UserNotifications** — habit reminders and encouragement notifications.
- **Universal Links** (Associated Domains) — invite links that open Wahj directly.
- **Swift Testing** — automated tests in `WahjTests`.
- **Color Sets** in the asset catalog for light and dark mode and both themes.

### Project Structure

```text
wahj/
├── Lamis/            My Habits, Missed Habit, Settings, habit store, reminders, sharing, meteor
│   └── Persistence/  SwiftData store and iCloud identity
├── Lujain/           Home, My Sky, first star, completed constellation
├── Mays/             Friends: journey page, choose a star, accept an invite
├── Zaha/             Friends: home, start a habit together
├── Shared/           Theme, backgrounds, tab bar, progress rules, Friends (CloudKit), notifications
├── Wahj/             App entry point, onboarding, Add Habit, assets and translations
├── WahjTests/        Automated tests (Swift Testing)
├── Config/           Info.plist additions
├── docs/             Screenshots, icons and project documentation
└── Wahj.xcodeproj    Xcode project
```

The project uses shared components and resources across its screens. The original team contributions are documented below.

> **Xcode:** The project uses folder references: a new file inside `Wahj/`, `Shared/`, `Lamis/`, `Lujain/`, `Mays/` or `Zaha/` is added to the app automatically (and inside `WahjTests/` to the tests). There is only one `@main` file (`Wahj/WahjApp.swift`).

> **Colors:** Use `Theme` or `AppTheme` and the Color Sets in `Wahj/Assets.xcassets`. Each Color Set has a light and dark value, and the app follows the appearance chosen in onboarding or Settings.

> **Screenshots:** Save a PNG in `docs/screenshots/` with a lowercase name and dashes (`my-habits.png`), then add a cell to the table above.

### Design and Colors

- [Figma design](https://www.figma.com/design/mYQ0TEcEO8A8MxJhZ3nzjY/Wahj?node-id=1-1322&t=43R1Los8qkt5NdsL-1)
- [Miro board](https://miro.com/app/board/uXjVELAB1IY=/?share_link_id=136314216548) (research, concept and task planning)

Colors are Color Sets in `Wahj/Assets.xcassets` (named `ThemeBg`, `ThemePink` and so on), each with a Light and a Dark version. `Shared/Theme.swift` gives them short names. Use the name (like `Theme.pink`) in code, never a hex code or `.white`, so every screen follows light and dark mode.

| Light | Dark | Name | Used for |
|:---:|:---:|---|---|
| ![FAF0FB](https://img.shields.io/badge/%20%20%20%20%20%20%20-FAF0FB) `#FAF0FB` | ![33203F](https://img.shields.io/badge/%20%20%20%20%20%20%20-33203F) `#33203F` | `Theme.bg` | Screen background |
| ![F4E3F6](https://img.shields.io/badge/%20%20%20%20%20%20%20-F4E3F6) `#F4E3F6` | ![4B2F5C](https://img.shields.io/badge/%20%20%20%20%20%20%20-4B2F5C) `#4B2F5C` | `Theme.card` | Cards, buttons, tab bar |
| ![DDBFE2](https://img.shields.io/badge/%20%20%20%20%20%20%20-DDBFE2) `#DDBFE2` | ![6A4A7C](https://img.shields.io/badge/%20%20%20%20%20%20%20-6A4A7C) `#6A4A7C` | `Theme.border` | Borders and thin lines |
| ![A0448F](https://img.shields.io/badge/%20%20%20%20%20%20%20-A0448F) `#A0448F` | ![F2B3E6](https://img.shields.io/badge/%20%20%20%20%20%20%20-F2B3E6) `#F2B3E6` | `Theme.pink` | Buttons, progress bars, icons |
| ![FFF6D6](https://img.shields.io/badge/%20%20%20%20%20%20%20-FFF6D6) `#FFF6D6` | ![FBEFC8](https://img.shields.io/badge/%20%20%20%20%20%20%20-FBEFC8) `#FBEFC8` | `Theme.cream` | Selected icon background |
| ![E6C4E6](https://img.shields.io/badge/%20%20%20%20%20%20%20-E6C4E6) `#E6C4E6` | ![6E3F8A](https://img.shields.io/badge/%20%20%20%20%20%20%20-6E3F8A) `#6E3F8A` | `Theme.tabActive` | Selected tab |
| ![38204A](https://img.shields.io/badge/%20%20%20%20%20%20%20-38204A) `#38204A` | ![FFF4FD](https://img.shields.io/badge/%20%20%20%20%20%20%20-FFF4FD) `#FFF4FD` | `Theme.text` | Text and icons |
| ![FFFFFF](https://img.shields.io/badge/%20%20%20%20%20%20%20-FFFFFF) `#FFFFFF` | ![33203F](https://img.shields.io/badge/%20%20%20%20%20%20%20-33203F) `#33203F` | `Theme.onAccent` | Text on pink buttons |
| ![F2B544](https://img.shields.io/badge/%20%20%20%20%20%20%20-F2B544) `#F2B544` | ![FFD60A](https://img.shields.io/badge/%20%20%20%20%20%20%20-FFD60A) `#FFD60A` | `Theme.starLit` | Filled star |

`Theme.decorLine` and `Theme.decorDot` are used by `StarryBackground`. The light/dark choice is saved with `@AppStorage("appearance")` and applied in `Wahj/WahjApp.swift`. The table shows the Purple theme; the Navy theme has its own Color Sets (`Navy…`).

---

## Development Roadmap

### Phases

| Phase | Purpose | Completed | Remaining | Status | Dependencies / blockers |
|---|---|---|---|---|---|
| Migration (Firebase to Apple) | Move data, identity and Friends to Apple's platform | SwiftData, private iCloud sync, Sign in with Apple, Friends on CloudKit, encouragement; Firebase removed from the app (2026-11-30). iCloud sync checked on an iPhone | Friends with two Apple Accounts (see Phase 1) | Completed with Deferred Validation | A second Apple Account |
| Phase 1: Backend and account reliability | Everything the account needs before release | Sign in with Apple revocation (Netlify function, deployed and checked); account deletion revokes first; restore keeps a theme chosen during restore (T4); first-launch restore (T3, T3b, T5); 175 app tests and 11 backend tests; Release build check | Friends two-account test: **NOT VERIFIED** (no second usable Apple Account available) | **CLOSED** (2026-12-10) | A second Apple Account, for the deferred test only |
| Phase 2: Invite hosting and privacy policy | Invite pages with a fallback for people without Wahj, the AASA file and Universal Links on the Netlify domain (no paid domain), plus preparing the privacy policy | Invite site live on `wahj-app.netlify.app`; app shares links there and still opens old `xtvkyx.github.io` links; both device checks passed; privacy policy draft prepared (not published) | Publish the privacy policy after Lamis reviews it (and adds the contact email) | **CLOSED** (2026-12-10) | Lamis's review of the policy text |
| Phase 3: UX and first-use experience | UX audit, guided onboarding with a constellation progress indicator, personalization, Settings audit, keeping the visual identity | All planned items implemented and unit-tested (202 tests, 2026-12-11): team feedback 1–3, Stage A (except the privacy link), Stages B, C and D; all committed and pushed | Device checks; privacy policy approval, publishing and its in-app link; English layout pass; commit approval | **In Progress** (implementation done; verification and approvals left) | Each stage needs Lamis's approval |
| Phase 4: Visual polish and final experience | Final visual refinements within the current design direction (no redesign, no new palette) | Nothing yet | [Phase 4 Plan](#phase-4-plan) | Not Started | Phase 3 |
| Phase 5: App Store preparation and launch | Everything App Review needs (see [Readiness Checklists](#readiness-checklists)) and launch preparation ([Phase 5 Plan](#phase-5-plan)) | Account deletion, Sign in with Apple and its revocation, Production schema checked once, invite links on the Netlify domain | See App Store Readiness | Not Started | Phases 3–4, Lamis's approval |

### Readiness Checklists

How it's calculated: each checklist below gives every item a weight (importance and effort, 100 in total). An item counts only when it is **implemented and validated** (tested, and checked on a device where that matters). Implemented-but-unverified, unknown and not-started items count as 0. Update the numbers only when a milestone is genuinely completed.

#### Development Progress (73 of 100)

| Category | Weight | Done | Status | Remaining work |
|---|---:|---:|---|---|
| Habits: create, edit, complete, points, streaks, monthly restore, reminders | 20 | 18 | Done, unit-tested and used daily on TestFlight | Reminder timing rules are provisional (awaiting a decision) |
| Constellations and My Sky (ten constellations) | 10 | 10 | Done, used on device | None |
| Account and data: Sign in with Apple, iCloud sync, restore, deletion and revocation | 20 | 20 | Done, validated in Phase 1 | None |
| Friends: create a journey and invite (one account) | 5 | 5 | Done, checked with one account | None |
| Friends: join, see each other's progress, encouragement (two accounts) | 10 | 0 | **NOT VERIFIED** | Two-account device test |
| Arabic (RTL) | 5 | 5 | Done, used daily | None |
| English (LTR) | 3 | 0 | Implemented, not fully checked on a device | A full English device pass |
| Language mixing on the missed-day screen | 2 | 0 | Fixed in Phase 3 and unit-tested; device check pending | Device check (TestFlight 1.0 (9)) |
| Themes and appearance: Purple, Navy, light and dark | 5 | 4 | Done; Navy checked on a device | Light mode device pass |
| Onboarding and first use | 10 | 4 | Phase 3 guided onboarding, tips and finishing moment implemented and unit-tested; device check pending | Device check (TestFlight 1.0 (9)) |
| Settings | 5 | 2 | Phase 3 Settings (four sections, intro replay, contact, terms) implemented and unit-tested; device check pending | Device check (TestFlight 1.0 (9)); privacy policy link |
| Invite links and hosting | 5 | 5 | Done: Netlify invite site live; dev app opens links on a device; fallback page checked in Safari (Phase 2) | None |

#### App Store Readiness (46 of 100)

| Category | Weight | Done | Status | Remaining work |
|---|---:|---:|---|---|
| Release build that uploads to App Store Connect | 10 | 10 | Done: TestFlight 1.0 (9) with all Phase 3 work uploaded and accepted on 2026-12-11 | None (each later build: archive, export, upload when approved) |
| CloudKit Production schema | 10 | 8 | Checked read-only on 2026-12-06 | Re-check for changes before submission |
| Account deletion with Sign in with Apple revocation (Guideline 5.1.1(v)) | 10 | 10 | Done and checked on a device | None |
| Revocation backend live | 5 | 5 | Done | None |
| Privacy policy: URL, and a link inside the app | 10 | 0 | Draft prepared (`netlify/drafts/privacy.html`), **not published**; the app has no link yet | Lamis reviews and adds the contact email; publish at `/privacy`; link it in the app (Phase 3 A) |
| Privacy manifest (`PrivacyInfo.xcprivacy`) | 5 | 5 | Done: UserDefaults reason CA92.1, no tracking, no collected data; in build 1.0 (9) | None |
| App Privacy answers in App Store Connect | 5 | 0 | Unknown | Fill in |
| Store listing: name, subtitle, description, keywords, category, age rating, support URL | 10 | 0 | Unknown | Write (Arabic and English) |
| App Store screenshots | 10 | 0 | Not made (README images are Xcode previews) | Make the required sizes |
| Export compliance (`ITSAppUsesNonExemptEncryption`) | 2 | 2 | Done: set to `NO` in Info.plist; in build 1.0 (9) | None |
| Final device regression on the release build with Production data | 10 | 3 | Production restore checked on Build 8 (2026-12-06); Phase 1 tests ran on the development build | Full pass on the submission build |
| Friends with two Apple Accounts | 5 | 0 | **NOT VERIFIED** | Two-account test |
| Universal Links on the release domain | 5 | 3 | Netlify site and Apple's CDN serve the AASA for both apps; checked on a device with the dev build | Check with the release app (new build) |
| Notes for App Review | 3 | 0 | Not written | Explain sign-in, Friends and deletion |

### Phase 2 Record

*Closed 2026-12-10.*

- **Site:** `netlify/site/`
  - `/i/CODE` serves the invite page with HTTP 200 (GitHub Pages returned 404 for it)
  - the AASA file lists `com.Lamis-AlJabli.wahj` and `.dev` for `/i/*`
  - a not-found page
  - security headers: strict content security policy, `no-referrer`, `noindex` on invites
  - configured in `netlify.toml`; the revocation function is unchanged
- **App:**
  - `InviteCode.webHost` is now `wahj-app.netlify.app`; `xtvkyx.github.io` links are still accepted
  - `Wahj.entitlements` lists both domains
- **Deploy:** Netlify CLI, deploy `6b19df55f16f39a5963cf599` (its files match commit `dccdd69`). Apple's AASA CDN serves the new file.
- **Rollback:**
  - publish the previous deploy `6b198d147ac262e5b14eb974` in Netlify (Deploys, then Publish deploy)
  - the app change is one host string plus one entitlement line
  - the GitHub Pages site (`invite-site/`) was not touched, so old links keep working
- **Tests:** backend and site 15/15. App: 176/176 on the iPhone 17 simulator, including the new Netlify host test.
- **Live checks** (no Apple contact), all PASS:
  - AASA (200, JSON, both apps)
  - invite page (200, headers)
  - bad code (not-found message)
  - unknown page (404)
  - function GET (405) and empty POST (400)
  - Apple CDN copy of the AASA
- **Device checks:** PASS, tapping the link in Notes opens the dev app; PASS, the link in Safari shows the fallback page.
- **Not verified:**
  - the main (release) app opening a Netlify link: needs a new build, since TestFlight Build 8 still shares GitHub Pages links
  - an old `xtvkyx.github.io` link opening the new build: the dev app isn't in that site's AASA

### TestFlight

*Uploaded 2026-12-11 with Lamis's approval; App Store Connect accepted it. Not submitted for App Review, not public.*

| | |
|---|---|
| Build | Wahj **1.0 (9)**, from commit `2ca0e93` (all Phase 3 work), production app `com.Lamis-AlJabli.wahj` |
| Archive | `~/Desktop/WahjBuilds/Wahj-app-store-2ca0e93.xcarchive` |
| Exported | `~/Desktop/WahjBuilds/export-2ca0e93/Wahj.ipa` (App Store Connect distribution, Apple Distribution signing, team 34W2334MUR) |
| Upload | 2026-12-11, from the same archive and options through Xcode's account (`xcodebuild -exportArchive`, destination upload); result "Upload succeeded", build 1.0 (9) (App Store Connect confirmed the previous build was 8) |
| Checked | push and iCloud set to Production, TestFlight enabled, debugging off; privacy manifest present; export compliance `NO`; no debug switches, secrets, dev app ID or «وهج Dev» name; 202 tests passed on the same code |
| CloudKit | Phase 3 adds no new iCloud record types or fields, so the Production schema needs no change for this build |
| Next | Lamis handles processing and tester setup in App Store Connect. Later builds: new commit, archive, export, upload when approved (the build number goes up automatically) |

### Phase 3 Plan

*Direction approved on 2026-12-10; implementation not yet approved.*

#### Team feedback (added 2026-12-11)

1. **Unlocking a new star seems to force adding a habit.** Check the current implementation first; if it's still there, make adding a habit optional. Details in [the issue below](#open-ux-issue-optional-habit-after-unlocking-a-star).
   *Status (2026-12-11): the issue was still present; implemented and unit-tested, device check pending.*
2. **Navigation between pages feels stiff.** Make the transitions smoother.
   *Status (2026-12-11): tab switches now drift about 20 points in the tapped tab's direction while fading (0.15 s, mirrored for English) with one still tab bar in RootView; device check passed (all seven checks). Add and Edit Habit open as the native bottom sheet everywhere (close button, swipe-down blocked while there are unsaved changes, with a leave prompt); device check deferred. The onboarding fade is kept as is, since onboarding will be replaced.*
3. **Notification messages need better wording.**
   *Status (2026-12-11): 9 of 20 texts reworded (Arabic number agreement for points and days, a misspelling, consistent «تضوي», less repetition), with English updated; Lamis to review the wording.*
4. **Prioritized habits:** either present them differently or give them more points. **Future consideration** (decided 2026-12-11): no new scoring system; points still come only from the completion log, 5 per day.

#### Deferred device checks (not done; repeat with Lamis's screen recording)

- **First star:** unlocking the next star from My Sky shows "Done" and doesn't require a habit. Couldn't be tested yet, because reaching it needs a completed first star.
- **Add/Edit Habit sheet:**
  1. the sheet's look and the space for the form
  2. swipe down closes when nothing changed
  3. swipe down is blocked with unsaved changes
  4. the close button asks before leaving
  5. the tab bar stays still behind the sheet
- **Notification wording on the device:** shows only when a reminder fires.

#### Stages

- **A, release requirements and quick wins:**
  - privacy manifest (`PrivacyInfo.xcprivacy`): *implemented 2026-12-11, `Wahj/PrivacyInfo.xcprivacy`, in the built app; no tracking, no collected data, UserDefaults reason CA92.1*
  - export compliance (`ITSAppUsesNonExemptEncryption`): *implemented 2026-12-11, `NO` in `Config/Info.plist` (only Apple's standard HTTPS and iCloud encryption)*
  - privacy policy, terms and support links in the app (sign-in screen and Settings)
  - explaining notifications before iOS asks: *implemented 2026-12-11 (`Lamis/NotificationExplanation.swift`). Nujaima explains, then iOS asks only after "Allow". It appears only when saving a habit with its reminder on, or starting or joining a journey; "Not now" means no prompt until the next such moment. Background scheduling and arriving encouragements no longer ask. Unit-tested; device check pending.*
  - the missed-day screen fix (language mixing, cut-off names, plural): *implemented 2026-12-11: one name per line, a count-aware title (عادة / عادتين / ٣ عادات / ١١ عادة), and nothing is cut off; unit-tested, visual check pending*
  - an English layout pass
  - **optional habit after unlocking a star** (see [the issue below](#open-ux-issue-optional-habit-after-unlocking-a-star))
  - invite-code fix: *done and committed 2026-12-11 (`Lamis/InviteValidity.swift`, `Shared/SharedJourneys.swift`). Missing, cancelled or expired codes are refused before any journey data is read; cancelling deletes the public invite; the inviter's refresh removes their own cancelled or expired public invites. Limitation: enforced by the app, not a server. Private-sharing redesign recorded for later. Unit-tested; device check pending.*
- **B, guided onboarding:** constellation progress indicator, an interactive "light your first star", first-habit suggestions.
  *Implemented and committed 2026-12-11: the new guided flow `Lamis/GuidedOnboarding.swift` replaces the old onboarding (welcome, theme unchanged, name, light your first star, choose your star, first habit); constellation progress indicator `Lamis/OnboardingProgress.swift`; suggestion chips in Add Habit (`Lamis/HabitSuggestions.swift`). The old `OnboardingView` and `WelcomeView` are kept unused (Ghala's files; removing them is Lamis's decision). Unit-tested; device check pending.*
- **C, discovery:** short tips after onboarding (TipKit), a finishing moment and Replay intro.
  *Implemented and committed 2026-12-11: finishing moment after the first habit (`Lamis/OnboardingFinish.swift`; later habits keep the saved alert); two tips (`Lamis/WahjTips.swift`), the + button first, then the tab bar after + has been used (never together); "See the intro again" in Settings replays the welcome and first-star steps without changing anything. Unit-tested; device check pending.*
- **D, Settings:** reorganized sections with one-line explanations.
  *Implemented and committed 2026-12-11: four sections with explanations: Look (color and light/dark, unchanged), Account, Notifications and language, About Wahj (replay the intro, contact wahj.support@gmail.com, Terms = Apple's standard licence agreement, version). The privacy policy link waits for the policy's approval and publishing. Unit-tested; device check pending.*
- **Deferred:**
  - value pages before sign-in (#10)
  - masculine/feminine Arabic forms of address (#11)
  - any "takes under a minute" wording, until onboarding duration has been measured

#### Open UX issue: optional habit after unlocking a star

*Implemented and committed 2026-12-11: from My Sky the main button is now "Done" and adding a habit is optional; onboarding still asks for the first habit. Unit tests pass; device check pending.*


*Current behavior:*
- After a constellation is completed, "choose the next star" in `Lujain/MySkyView.swift` opens `Wahj/StarSelectionView.swift` as a sheet.
- Tapping a star selects it right away, but the screen's only main button is "أضف عاداتك" (Add your habits), which opens `AddHabitView`. There's a back button, but nothing says "Continue" or "Done".
- The same screen is used in onboarding, where adding the first habit is required.
- No commit has addressed this, and no test covers this flow (`NewConstellationsTests` covers unlocking only).

*Acceptance criteria:*
- Completing a star unlocks the next one exactly as now (points, rewards and constellation logic unchanged).
- When choosing the next star from My Sky, a clear "Done" or "Continue" action saves the choice and closes the screen without adding a habit.
- Adding a habit stays available as an optional action.
- Onboarding still asks for the first habit.
- Works in Arabic (RTL) and English (LTR).

*Tests:*
- unit tests showing that choosing a star outside onboarding needs no new habit, and that onboarding still requires one
- the existing constellation tests still pass
- a device check of the celebration, choosing the next star, and closing without adding a habit

### Phase 4 Plan

*Not started. Team feedback, added 2026-12-11. Preserve the current design direction: no full redesign, no new color palette.*

1. Slightly refine the existing theme so it works better with purple.

   *Also planned for Phase 4 (2026-12-11): the full Arabic copy review in batches, in everyday Saudi Arabic (the approved Sabbah-style voice). Lamis is planning to remove the Navy theme; don't change it until she decides.*

2. Adjust the pink so it complements the purple instead of competing with it.
3. Improve the home-screen star so it looks integrated with its orbit.

### Phase 5 Plan

*Not started. Added 2026-12-11.*

- The App Store requirements in [Readiness Checklists](#readiness-checklists).
- Create a Wahj LinkedIn presence as part of launch preparation.
- Google sign-in: **future consideration only**, not to be implemented now.

### Future Work

Ideas we may explore later. They are not built, approved, or in progress.

<table>
  <tr>
    <td width="44" align="center"><img src="docs/icons/companion.svg" width="28" alt=""></td>
    <td><b>Nujaima AI Companion</b><br><sub>A conversational companion that helps reflect on habits, offers encouragement, plans routines and explains progress.</sub></td>
    <td align="right" width="120"><img src="docs/icons/future-idea.svg" width="104" alt="Future idea"></td>
  </tr>
  <tr>
    <td width="44" align="center"><img src="docs/icons/sky.svg" width="28" alt=""></td>
    <td><b>My Sky, Further Exploration</b><br><sub>A more immersive sky with richer star and constellation interactions and smoother exploration and navigation.</sub></td>
    <td align="right" width="120"><img src="docs/icons/future-idea.svg" width="104" alt="Future idea"></td>
  </tr>
</table>

---

## Project Status and Decisions

### Current State

*For future work sessions: the established state, so settled questions aren't asked again. Rules live in [AGENTS.md](AGENTS.md).*

| Area | Current state |
|---|---|
| Project identity | A habit app where completed habits earn stars that build real constellations. Purple space theme (Navy is an additional choice), Nujaima the star mascot, constellation artwork. No emojis anywhere |
| Architecture | SwiftUI. `Wahj/ContentView.swift` handles sign-in, then `Wahj/SignedInRootView.swift` shows onboarding (theme and name, welcome, choose a star, first habit), then `Lamis/RootView.swift` shows the tabs (Home, My Habits, My Sky, Friends). Settings opens from the gear button (`Wahj/AccountMenu.swift`, `Lamis/SettingsView.swift`). Data: SwiftData plus CloudKit (`Lamis/Persistence/`), Friends in `Shared/SharedJourneys.swift`. Revocation backend in `netlify/` |
| Language support | Arabic (RTL, default) and English (LTR), chosen in Wahj (`Lamis/AppLanguage.swift`), applied live with `appLayoutDirection`. All strings are in `Wahj/Localizable.xcstrings`. Check both directions for every UI change |
| Branch rules | App Store work only on `app-store`; Academy work (`main`, `integration/*`) stays separate and is never merged or pushed to |
| Phase 1 and 2 | Both **CLOSED** on 2026-12-10. Phase 1's Friends two-account test is deferred: **NOT VERIFIED** (no second usable Apple Account available). Don't repeat completed tests unless an issue requires it |
| Git state (2026-12-11) | `app-store` and `origin/app-store`: all implemented Phase 3 work is committed and pushed (invite fix `a7d7b30`, then the rest of Phase 3). Not committed: `netlify/drafts/privacy.html` (awaiting review). Never commit: the local `.dev` configuration (`Wahj.xcodeproj/project.xcproj`), `xcshareddata/xcodecloud/`, and the dev app's display name that Debug builds write into `Wahj/InfoPlist.xcstrings` («وهج Dev»; restore that file before committing) |
| UX review | Based on two reference recordings of another habit app (onboarding and first use, plus Settings), used as inspiration only, never copied |
| Workflow | Analyze first, present recommendations, wait for Lamis's approval, then implement in approved stages. No commits, pushes, deploys, TestFlight or Production changes without explicit approval |

### Decisions Already Made

- The Purple theme stays exactly as it is; new themes are extra choices.
- Points, stars and streaks always come from the completion log.
- Restoring a streak forgives a whole calendar day (all habits), once a month.
- Shared-star deductions are off; re-enable them only with a version check.
- The Friends journey menu lists journeys with an active friend; solo journeys appear under "Waiting for friends".
- The Sign in with Apple button: the system button when its language matches Wahj's, otherwise Apple's official artwork.
- The revocation backend:
  - deployed with the Netlify CLI only: no GitHub connection, no automatic deploys
  - secrets only in Netlify settings, never in the repository or a chat
- CloudKit Production and Apple Developer settings change only with explicit approval.
- The reference app is inspiration only.
- New screens, UI elements, onboarding changes and visual additions use the existing **Purple theme as the design baseline**: no new Navy-based styling, no unnecessary palette growth. Navy stays as an existing option, unchanged (decided 2026-12-10).

### Pending Items

- Friends two-account test: NOT VERIFIED, needs a second Apple Account.
- Reminder timing rules: provisional, awaiting a decision.
- Whether the monthly streak restore follows the Hijri or Gregorian month: last recorded as open (2026-12-03), current status unknown.
- Publish the privacy policy: needs Lamis's review of `netlify/drafts/privacy.html` and a contact email.
- Phase 3 (next): direction approved on 2026-12-10, implementation not yet approved. #10 and #11 deferred. Includes the optional-habit-after-star fix.

---

## Team

### Original Team

Wahj was originally developed as a collaborative project during the Apple Developer Academy. The following contributors worked on its original development.

| Member | Screens | Socials |
|---|---|---|
| Ghala | Sign in, appearance, name, welcome, first-time experience | [GitHub](https://github.com/lolo67fa) · [LinkedIn](https://www.linkedin.com/in/ghala-a-670a62380/) |
| Ghaida | Daily habits flow: create a habit, set a duration, mark as done | [GitHub](https://github.com/Ghhaidaa) · [LinkedIn](https://www.linkedin.com/in/ghaida-bin-maadi-92674231a/) |
| Lujain | Home, first star, completed constellation, Stars design artist | [GitHub](https://github.com/lujainayman1602-ux) · [LinkedIn](https://www.linkedin.com/in/lujain-ayman-9269b223a/) |
| Lamis | My Habits, Missed Habit, Add Habit, Settings | [GitHub](https://github.com/xtvkyx) · [LinkedIn](https://www.linkedin.com/in/lamis-aljabli/) |
| Mays | Friends: home, choose a habit, choose a constellation, invitation, progress | [GitHub](https://github.com/maysAlh) · [LinkedIn](https://www.linkedin.com/in/mays-alhammad-300954326/) |
| Zaha | Friends: home, choose a habit, choose a constellation, invitation, progress | [GitHub](https://github.com/zaha7) · [LinkedIn](https://www.linkedin.com/in/zaha-a-257635215/) |

All screens are connected in one app: sign in → onboarding → choose a star → add a habit → tabs (Home, My Habits, My Sky, Friends).

### Current Development

**Lamis Al-Jabli — Developer & Maintainer**

Continuing development and maintenance of Wahj following the original collaborative project, with a focus on improving the app, transitioning its data infrastructure to Apple's ecosystem, testing, performance improvements, and preparing for App Store release.

- [GitHub](https://github.com/xtvkyx)
- [LinkedIn](https://www.linkedin.com/in/lamis-aljabli/)

---

*Wahj is currently being prepared for its App Store release.*
