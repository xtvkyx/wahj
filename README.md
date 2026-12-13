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

*Last updated: 2026-12-13. **Version 1.0 release build prepared for App Store submission** (see [TestFlight](#testflight) for the build number and upload result). It includes the post-build-11 fixes (gender question, accepted invites, duration selector, approved legal pages), the constellation points fix, the daily morning and evening greetings and the new app icon. **Phases 3 and 4 are DONE**; Phase 5 (App Store preparation and launch) is **in progress**: the remaining steps are in App Store Connect (see [Pending Items](#pending-items)).*

| Measure | Progress | |
|---|---|---|
| **Development Progress** | `████████████████░░░░` | **79%** |
| **App Store Readiness** | `████████████░░░░░░░░` | **61%** |

The numbers count only work that is implemented **and** verified. Lamis tested build 1.0 (11) on her iPhone (2026-12-12): onboarding passed, so Development Progress rose from 73% to 79%. Two bugs found in that test (the gender question asked twice, and an accepted invite still listed as pending on the sender's phone) are fixed in code but **not yet in a build**, so the items they affect stay unverified until the next TestFlight build is checked.

App Store Readiness: 46% → 56% on 2026-12-13 (screenshots prepared and approved, 7 of 10 until uploaded; age rating, content rights and licence agreement set, 3 of 10 for the store listing), then 61% the same day: the privacy policy is live at https://wahj.link/privacy (checked; Arabic), 5 of 10 until the in-app pages are checked on the release build and an English policy exists. Development Progress stays at 79% until the release build is checked on a device.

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

**App Store screenshots (version 1.0)**, from real build 11 captures, Arabic and English:

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/app-store/01-home-ar.jpg" width="170"></td>
    <td align="center"><img src="docs/screenshots/app-store/02-mysky-ar.jpg" width="170"></td>
    <td align="center"><img src="docs/screenshots/app-store/03-friends-ar.jpg" width="170"></td>
    <td align="center"><img src="docs/screenshots/app-store/04-allstars-ar.jpg" width="170"></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/app-store/01-home-en.jpg" width="170"></td>
    <td align="center"><img src="docs/screenshots/app-store/02-mysky-en.jpg" width="170"></td>
    <td align="center"><img src="docs/screenshots/app-store/03-friends-en.jpg" width="170"></td>
    <td align="center"><img src="docs/screenshots/app-store/04-allstars-en.jpg" width="170"></td>
  </tr>
</table>

**Earlier screens by each team member** (Xcode previews from November 2026, before the Khuzama palette; kept for the team record):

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

The App Store screenshots are in `docs/screenshots/app-store/` (reduced copies; the 1206 × 2622 originals for App Store Connect are kept outside the repository). The team's earlier screens are in `docs/screenshots/`.

### Features

- Mark a habit as done once a day to earn 5 points; 100 points light up a constellation.
- Ten constellations: Little Dipper, Big Dipper, Cassiopeia, Orion, Scorpius, Draco, Suhail, Al-Thurayya, Al-Mirzam and Al-Simak. Completing one opens the next.
- Daily streaks, with one monthly restore that forgives a whole missed day across your habits.
- Create habits with an icon, days, a duration and reminders (several a day if you like).
- Do habits with friends: invite them with a link or code from the iOS share sheet, follow your shared star together and see each other's progress.
- Encourage friends once a day.
- Explore your personal sky and completed constellations in My Sky.
- Arabic (right-to-left) and English, in Wahj's purple look, light and dark.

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
- **Color Sets** in the asset catalog for light and dark mode (one Purple theme since Phase 4).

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

Colors are Color Sets in `Wahj/Assets.xcassets` (named `ThemeBg`, `ThemePink` and so on), each with a Light and a Dark version. `Shared/Theme.swift` and `Shared/AppTheme.swift` give them short names. Use the name (like `Theme.pink`) in code, never a hex code or `.white`, so every screen follows light and dark mode.

**Palette: our purple × Saudi Khuzama (الخزامى) × starlight gold** (Phase 4, approved by Lamis on 2026-12-12; implemented, device check pending). The purples stay the foundation; the pink accent is replaced by Khuzama; gold stays for stars, points and rewards. The Color Set keeps its old name `ThemePink`, so every screen picked up the new accent without layout changes.

| Role | Name in code | Light (current) | Dark (current) | Dark before Phase 4 |
|---|---|:---:|:---:|:---:|
| Screen background | `Theme.bg` | ![F7F1FB](https://img.shields.io/badge/%20%20%20%20%20%20%20-F7F1FB) `#F7F1FB` | ![33203F](https://img.shields.io/badge/%20%20%20%20%20%20%20-33203F) `#33203F` | ![33203F](https://img.shields.io/badge/%20%20%20%20%20%20%20-33203F) `#33203F` |
| Cards, rows, tab bar | `Theme.card` | ![EFE6F7](https://img.shields.io/badge/%20%20%20%20%20%20%20-EFE6F7) `#EFE6F7` | ![4B2F5C](https://img.shields.io/badge/%20%20%20%20%20%20%20-4B2F5C) `#4B2F5C` | ![4B2F5C](https://img.shields.io/badge/%20%20%20%20%20%20%20-4B2F5C) `#4B2F5C` |
| Text fields, softer cards | `AppTheme.field` | ![EFE6F7](https://img.shields.io/badge/%20%20%20%20%20%20%20-EFE6F7) `#EFE6F7` | ![432A52](https://img.shields.io/badge/%20%20%20%20%20%20%20-432A52) `#432A52` | ![432A52](https://img.shields.io/badge/%20%20%20%20%20%20%20-432A52) `#432A52` |
| Primary purple: constellation cards, sky | `AppTheme.elevated` | ![5E3A86](https://img.shields.io/badge/%20%20%20%20%20%20%20-5E3A86) `#5E3A86` | ![6E3F8A](https://img.shields.io/badge/%20%20%20%20%20%20%20-6E3F8A) `#6E3F8A` | ![6E3F8A](https://img.shields.io/badge/%20%20%20%20%20%20%20-6E3F8A) `#6E3F8A` |
| **Khuzama accent**: buttons, selected days and chips, toggles, accent icons and text | `Theme.pink` / `AppTheme.accent` (Color Set `ThemePink`) | ![744793](https://img.shields.io/badge/%20%20%20%20%20%20%20-744793) `#744793` | ![C6A7E6](https://img.shields.io/badge/%20%20%20%20%20%20%20-C6A7E6) `#C6A7E6` | ![F2B3E6](https://img.shields.io/badge/%20%20%20%20%20%20%20-F2B3E6) `#F2B3E6` |
| Text on the accent | `Theme.onAccent` | ![FFFFFF](https://img.shields.io/badge/%20%20%20%20%20%20%20-FFFFFF) `#FFFFFF` | ![33203F](https://img.shields.io/badge/%20%20%20%20%20%20%20-33203F) `#33203F` | ![33203F](https://img.shields.io/badge/%20%20%20%20%20%20%20-33203F) `#33203F` |
| Solid shadow under accent buttons | `AppTheme.accentShadow` | ![4E2E6B](https://img.shields.io/badge/%20%20%20%20%20%20%20-4E2E6B) `#4E2E6B` | ![4A2C63](https://img.shields.io/badge/%20%20%20%20%20%20%20-4A2C63) `#4A2C63` | ![591258](https://img.shields.io/badge/%20%20%20%20%20%20%20-591258) `#591258` |
| Selected tab, selected backgrounds (lavender tint) | `Theme.tabActive` | ![E2D4F0](https://img.shields.io/badge/%20%20%20%20%20%20%20-E2D4F0) `#E2D4F0` | ![5B3C78](https://img.shields.io/badge/%20%20%20%20%20%20%20-5B3C78) `#5B3C78` | ![6E3F8A](https://img.shields.io/badge/%20%20%20%20%20%20%20-6E3F8A) `#6E3F8A` |
| Text and icons | `Theme.text` | ![38204A](https://img.shields.io/badge/%20%20%20%20%20%20%20-38204A) `#38204A` | ![FFF4FD](https://img.shields.io/badge/%20%20%20%20%20%20%20-FFF4FD) `#FFF4FD` | ![FFF4FD](https://img.shields.io/badge/%20%20%20%20%20%20%20-FFF4FD) `#FFF4FD` |
| Secondary text, captions | `AppTheme.textSecondary` | ![5F4A70](https://img.shields.io/badge/%20%20%20%20%20%20%20-5F4A70) `#5F4A70` | ![DCCDEB](https://img.shields.io/badge/%20%20%20%20%20%20%20-DCCDEB) `#DCCDEB` | ![E3C8EA](https://img.shields.io/badge/%20%20%20%20%20%20%20-E3C8EA) `#E3C8EA` |
| Borders, inactive states | `Theme.border` | ![D6C6E6](https://img.shields.io/badge/%20%20%20%20%20%20%20-D6C6E6) `#D6C6E6` | ![6A4A7C](https://img.shields.io/badge/%20%20%20%20%20%20%20-6A4A7C) `#6A4A7C` | ![6A4A7C](https://img.shields.io/badge/%20%20%20%20%20%20%20-6A4A7C) `#6A4A7C` |
| Orbit lines of the space background | `AppTheme.orbit` | ![D6C6E6](https://img.shields.io/badge/%20%20%20%20%20%20%20-D6C6E6) `#D6C6E6` | ![6A417F](https://img.shields.io/badge/%20%20%20%20%20%20%20-6A417F) `#6A417F` | ![6A417F](https://img.shields.io/badge/%20%20%20%20%20%20%20-6A417F) `#6A417F` |
| Points and streak | `AppTheme.points` | ![8A5A10](https://img.shields.io/badge/%20%20%20%20%20%20%20-8A5A10) `#8A5A10` | ![FBEFC8](https://img.shields.io/badge/%20%20%20%20%20%20%20-FBEFC8) `#FBEFC8` | ![FBEFC8](https://img.shields.io/badge/%20%20%20%20%20%20%20-FBEFC8) `#FBEFC8` |
| Gold: rewards and achievements | `AppTheme.gold` | ![B7791F](https://img.shields.io/badge/%20%20%20%20%20%20%20-B7791F) `#B7791F` | ![FFEBA6](https://img.shields.io/badge/%20%20%20%20%20%20%20-FFEBA6) `#FFEBA6` | ![FFEBA6](https://img.shields.io/badge/%20%20%20%20%20%20%20-FFEBA6) `#FFEBA6` |
| Lit stars (starlight) | `Theme.starLit` | ![F2B544](https://img.shields.io/badge/%20%20%20%20%20%20%20-F2B544) `#F2B544` | ![FFD60A](https://img.shields.io/badge/%20%20%20%20%20%20%20-FFD60A) `#FFD60A` | ![FFD60A](https://img.shields.io/badge/%20%20%20%20%20%20%20-FFD60A) `#FFD60A` |
| Soft cream: selected icon background | `Theme.cream` | ![FFF6D6](https://img.shields.io/badge/%20%20%20%20%20%20%20-FFF6D6) `#FFF6D6` | ![FBEFC8](https://img.shields.io/badge/%20%20%20%20%20%20%20-FBEFC8) `#FBEFC8` | ![FBEFC8](https://img.shields.io/badge/%20%20%20%20%20%20%20-FBEFC8) `#FBEFC8` |

Notes:
- **Khuzama #744793 is an estimate.** It was sampled from the Ministry of Culture's reception-carpet video (average of plain areas, #6D428B to #744793); no official HEX or Pantone value is published (the Ministry and the Royal Protocol describe the colour only as the lavender flower's).
- **Dark mode uses Khuzama's light tint #C6A7E6 as the accent** (with dark text on it, like the pink before), because Khuzama #744793 itself is too dark on the night purples: 2.2:1 as text and 1.65:1 against the cards for selected states. The tint gives 7.1:1 on the background, 5.4:1 against the cards and 7.1:1 for labels on it. The palette preview had shown #744793 as the dark-mode button fill; see the decision in [Pending Items](#pending-items).
- **Light mode:** Khuzama #744793 on the background 6.2:1, white on Khuzama 6.85:1; the light background lost its pink cast; points use a readable gold #8A5A10 (4.9 to 5.3:1) instead of magenta.
- Unchanged Color Sets not in the table: `Theme.decorLine` and `Theme.decorDot` (used by `StarryBackground`; the light decor dot is now #DDD0EC), `AppTheme.error`. The light/dark choice is saved with `@AppStorage("appearance")` and applied in `Wahj/WahjApp.swift`.
- **Navy was removed in Phase 4:** its `Navy…` Color Sets are deleted and a saved or synced "navy" opens in Purple.

---:|:---:|---|---|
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
| Phase 3: UX and first-use experience | UX audit, first-use experience, personalization, Settings audit, keeping the visual identity | Implemented (2026-12-11 to 2026-12-12): team feedback 1–5 (incl. the floating tab bar fix), Stage A (except the privacy link), the original onboarding restored at Lamis's request with the constellation step indicator, tips and habit ideas, Settings (four sections, own back button), notifications (persistent "Not now"), missed-day screen, English layout fixes. Final round (2026-12-12, build 1.0 (11)): ذكر / أنثى choice with masculine/feminine Arabic, skip on star selection and the first habit, signing in again opens Home, times-a-day wheel, in-app Privacy Policy and Terms, Contact Us email with a fixed subject, decorative «» removed. Last automated run: 217 tests passed (before the final round; not re-run since) | None. Follow-up validation (post-build-11 fixes, remaining device checks) moves to Phase 5 and [Pending Items](#pending-items) | **DONE** (2026-12-12; build 1.0 (11) checked on Lamis's device) | None |
| Phase 4: Visual polish and final experience | Final visual refinements within the current design direction | Implemented (2026-12-11 to 2026-12-12): Navy removed with a safe fallback, pink replaced by Khuzama, Najima moving along her orbit, constellation step indicator, missed-day screen, Home adjustments (Najima's word, day stars, Khuzama selected day), Arabic copy review; final round: warmer morning and evening notifications with the name and gender, الثريا drawn with lines, original drawings for المرزم and السماك | None. Follow-up validation moves to Phase 5 and [Pending Items](#pending-items); Home redesign on hold and guidance identity paused by Lamis's decision ([Phase 4 Plan](#phase-4-plan)) | **DONE** (2026-12-12; build 1.0 (11) checked on Lamis's device) | None |
| Phase 5: App Store preparation and launch | Everything App Review needs (see [Readiness Checklists](#readiness-checklists)) and launch preparation ([Phase 5 Plan](#phase-5-plan)) | Account deletion, Sign in with Apple and its revocation, Production schema checked once, invite links on the Netlify domain | Next TestFlight build with the follow-up changes (gender-question fix, Friends pending-invite fix, duration selector without + / −, approved in-app legal pages), then targeted device checks; Friends with two Apple Accounts; remaining group feedback and regression checks; publish the web privacy policy; everything else in App Store Readiness; App Store submission | **In Progress** (since 2026-12-12) | The next TestFlight build |

### Readiness Checklists

How it's calculated: each checklist below gives every item a weight (importance and effort, 100 in total). An item counts only when it is **implemented and validated** (tested, and checked on a device where that matters). Implemented-but-unverified, unknown and not-started items count as 0. Update the numbers only when a milestone is genuinely completed.

#### Development Progress (79 of 100)

| Category | Weight | Done | Status | Remaining work |
|---|---:|---:|---|---|
| Habits: create, edit, complete, points, streaks, monthly restore, reminders | 20 | 18 | Done, unit-tested and used daily on TestFlight; times a day now chosen from a wheel (1.0 (11), not yet checked on a device) | Reminder timing rules are provisional (awaiting a decision) |
| Constellations and My Sky (ten constellations) | 10 | 10 | Done, used on device; 1.0 (11) adds lines to الثريا and new drawings for المرزم and السماك | Look at the three drawings on a device |
| Account and data: Sign in with Apple, iCloud sync, restore, deletion and revocation | 20 | 20 | Done, validated in Phase 1 | None |
| Friends: create a journey and invite (one account) | 5 | 5 | Done, checked with one account | None |
| Friends: join, see each other's progress, encouragement (two accounts) | 10 | 0 | **NOT VERIFIED** | Two-account device test |
| Arabic (RTL) | 5 | 5 | Done, used daily | None |
| English (LTR) | 3 | 0 | Implemented; fixes in Phases 3–4 (Settings and Language back button, RTL-safe iCloud note); not fully checked on a device | A full English device pass |
| Language mixing on the missed-day screen | 2 | 0 | Fixed in Phase 3 and unit-tested; redesigned in Phase 4 (shared orbit, clouded stars); device check pending | Device check (next TestFlight build) |
| Themes and appearance: Purple, light and dark | 5 | 4 | Purple only (Navy removed, safe fallback); Khuzama accent (Phase 4); dark mode used daily before the palette change | Light and dark device pass with the Khuzama palette |
| Onboarding and first use | 10 | 10 | Passed on 1.0 (11) (2026-12-12): ذكر / أنثى first step, skip on star selection and the first habit, Home navigation. Fix after the test: Home asked for ذكر / أنثى again after onboarding; fixed, and Lamis confirmed Home no longer asks (2026-12-12); not in build 11 | Check the fix on the next TestFlight build (Phase 5) |
| Settings | 5 | 2 | Four sections with explanations, own back button; Look: System / Light / Dark; Account: name and ذكر / أنثى; About Wahj: intro replay, Contact Us (email with the fixed subject «وهج \| Wahj»), Privacy Policy and Terms of Use pages inside Wahj, version (1.0 (11)) | Device check on 1.0 (11) |
| Invite links and hosting | 5 | 5 | Done: Netlify invite site live; dev app opens links on a device; fallback page checked in Safari (Phase 2) | None |

#### App Store Readiness (56 of 100)

| Category | Weight | Done | Status | Remaining work |
|---|---:|---:|---|---|
| Release build that uploads to App Store Connect | 10 | 10 | Done: TestFlight 1.0 (11) with the final Phases 1–4 round uploaded on 2026-12-12 (1.0 (10) earlier the same day) | None (each later build: archive, export, upload when approved) |
| CloudKit Production schema | 10 | 8 | Checked read-only on 2026-12-06 | Re-check for changes before submission |
| Account deletion with Sign in with Apple revocation (Guideline 5.1.1(v)) | 10 | 10 | Done and checked on a device | None |
| Revocation backend live | 5 | 5 | Done | None |
| Privacy policy: URL, and a link inside the app | 10 | 5 | Live at **https://wahj.link/privacy** (checked 2026-12-13; Arabic, the approved text; support email `wahj.support@gmail.com`, also linked from https://wahj.link). In-app Privacy Policy and Terms (`Lamis/LegalPages.swift`, Arabic and English) are in the release build | English web version of the policy; device check of the in-app pages on the release build |
| Privacy manifest (`PrivacyInfo.xcprivacy`) | 5 | 5 | Done: UserDefaults reason CA92.1, no tracking, no collected data; in build 1.0 (9) | None |
| App Privacy answers in App Store Connect | 5 | 0 | Unknown | Fill in |
| Store listing: name, subtitle, description, keywords, category, age rating, support URL | 10 | 3 | Set in App Store Connect by Lamis (2026-12-13): age-rating questionnaire completed (calculated rating **4+**); Content Rights answered; Apple's standard License Agreement (EULA) selected | Name, subtitle, description, keywords, category, support URL (Arabic and English) |
| App Store screenshots | 10 | 7 | **Prepared and approved, not uploaded** (2026-12-13): 4 Arabic and 4 English screenshots (Home, My Sky, Friends, Choose your star), real app captures in a Khuzama-themed iPhone mockup; dark mode. Exported at 1320 × 2868 (6.9″) and **1206 × 2622** (iPhone with Dynamic Island, medium display), JPEG, RGB, no transparency. Files are kept outside the repository (`~/Desktop/WahjBuilds/app-store-previews/final-1206/ar` and `/en`) | Upload each set to its localization in App Store Connect |
| Export compliance (`ITSAppUsesNonExemptEncryption`) | 2 | 2 | Done: set to `NO` in Info.plist; in build 1.0 (9) | None |
| Final device regression on the release build with Production data | 10 | 3 | Production restore checked on Build 8 (2026-12-06); Phase 1 tests ran on the development build | Full pass on the submission build |
| Friends with two Apple Accounts | 5 | 0 | **NOT VERIFIED** | Two-account test |
| Universal Links on the release domain | 5 | 3 | Netlify site and Apple's CDN serve the AASA for both apps; checked on a device with the dev build | Check with the release app (new build) |
| Notes for App Review | 3 | 0 | Drafted (2026-12-13): access without a demo account, core flow, Friends (iCloud, invite link or code, a second Apple Account to join; only the shared habit and its progress are shared), account deletion | Enter in App Store Connect |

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

*Latest: Wahj **1.0 (12)**, the **version 1.0 App Store submission build**, uploaded 2026-12-13 ("Upload succeeded"; App Store Connect confirmed build 12 and was processing it). Attaching it to version 1.0, submitting for App Review (manual release) and TestFlight testers are done by Lamis in App Store Connect.*

| | |
|---|---|
| Build | Wahj **1.0 (12)**, from commit `c747177` (adds to build 11: gender-question fix, accepted-invite fix, duration selector without + / −, approved legal pages, constellation points fix, daily morning and evening greetings, new app icon), production app `com.Lamis-AlJabli.wahj` |
| Archive | Release, from a clean checkout of `c747177` (minimum iOS **17.0**; no local `.dev` configuration): `~/Desktop/WahjBuilds/Wahj-app-store-c747177.xcarchive` |
| Checked before upload | bundle ID `com.Lamis-AlJabli.wahj`, version 1.0, display name «وهج» (no «وهج Dev»), `ITSAppUsesNonExemptEncryption` false, privacy manifest present, signature valid |
| Upload | 2026-12-13 through Xcode's account (`xcodebuild -exportArchive`, App Store Connect distribution, team 34W2334MUR); "Upload succeeded"; build 12 confirmed in the upload log. Distribution signing: push `production`, iCloud `Production` |
| Tests | Full unit suite on the release source (iOS 17 project): 226 tests, 224 passed. 2 checks in `Phase4VisualTests.habitsLeftWording` failed because the test simulator's Wahj language was English (the Arabic wording then gets Western digits); the app itself always uses one language for both. Not a release blocker |
| Verification | Not yet checked on a device |

*Build 11 (internal testing, 2026-12-12):*

| | |
|---|---|
| Build | Wahj **1.0 (11)**, from commit `30d0c20` (final Phases 1–4 round: ذكر / أنثى and masculine/feminine Arabic, onboarding skips, sign-in opens Home, times-a-day wheel, warmer notifications, constellation drawings, in-app Privacy Policy and Terms, Contact Us email, «» removed), production app `com.Lamis-AlJabli.wahj` |
| Archive | Release, from a clean checkout of `30d0c20` (no local `.dev` configuration or preview files): `~/Desktop/WahjBuilds/Wahj-app-store-30d0c20.xcarchive` |
| Checked before upload | bundle ID `com.Lamis-AlJabli.wahj`, version 1.0, display name «وهج» (no «وهج Dev» anywhere in the app), export compliance `NO`, privacy manifest present, signature valid |
| Upload | 2026-12-12 through Xcode's account (`xcodebuild -exportArchive`, App Store Connect distribution, team 34W2334MUR); result "Upload succeeded"; the upload log confirms build 11 (previous build 10) |
| Warnings | One compiler warning, not new: a main-actor call in `Lamis/LamisView.swift:101`. It doesn't block the build |
| Tests | Not run for this build (Lamis runs tests and device checks). Two test files were updated for the new Settings rows and constellation drawings |
| CloudKit | No new iCloud record types or fields, so the Production schema needs no change. The ذكر / أنثى choice is saved on the iPhone only |
| Verification | Not yet checked on a device: see the device checks in [Pending Items](#pending-items) |

*Previous: 1.0 (10), uploaded 2026-12-12 from `8869136`; 1.0 (9), uploaded 2026-12-11 from `2ca0e93`.*

### Phase 3 Plan

*DONE (2026-12-12; implemented 2026-12-11 to 2026-12-12, build 1.0 (11) checked on Lamis's device). Follow-up validation is tracked under Phase 5 and [Pending Items](#pending-items). Stage B's guided onboarding and Stage C's finishing moment and intro replay were later stopped at Lamis's request: the original onboarding is back with the constellation step indicator (see [Phase 4 Plan](#phase-4-plan)).*

#### Team feedback (added 2026-12-11)

1. **Unlocking a new star seems to force adding a habit.** Check the current implementation first; if it's still there, make adding a habit optional. Details in [the issue below](#open-ux-issue-optional-habit-after-unlocking-a-star).
   *Status (2026-12-11): the issue was still present; implemented and unit-tested, device check pending.*
2. **Navigation between pages feels stiff.** Make the transitions smoother.
   *Status (2026-12-11): tab switches now drift about 20 points in the tapped tab's direction while fading (0.15 s, mirrored for English) with one still tab bar in RootView; device check passed (all seven checks). Add and Edit Habit open as the native bottom sheet everywhere (close button, swipe-down blocked while there are unsaved changes, with a leave prompt); device check deferred. The onboarding fade is kept as is, since onboarding will be replaced.*
3. **Notification messages need better wording.**
   *Status (2026-12-11): 9 of 20 texts reworded (Arabic number agreement for points and days, a misspelling, consistent «تضوي», less repetition), with English updated. 2026-12-12: four more lines made natural («مساء الخير» instead of the reply form «مساء النور», «صار لك ٣ أيام تضوي…», «خلص «…» وتضوي جزء جديد من نجمتك», «…مشتاقة لك، ارجع ضويها»). Device check pending.*
4. **Prioritized habits:** either present them differently or give them more points. **Future consideration** (decided 2026-12-11): no new scoring system; points still come only from the completion log, 5 per day.
5. **Content hidden behind the floating tab bar** (added 2026-12-11; a usability fix, not polish). Every scrollable screen needs enough bottom space for every row and control to be reached, especially Settings, Home and Friends.
   *Investigated 2026-12-11 on the iPhone 17 simulator (402×874; the bar spans y 757 to 832):*
   - **Home:** at full scroll the last habit row (744 to 809) is about 52 pt under the bar and can't be tapped (the tap lands on a tab)
   - **My Habits:** the last card (738 to 824) is about 67 pt under the bar; its ⋯ button can't be tapped
   - **Friends** (without iCloud, one page, no scrolling) and **My Star** (no scrolling): bottom controls clear the bar by 9 and 14 pt and work
   - **Settings:** not measured yet (the simulator session ended); it needs the same check
   - **Cause:** on Home and My Habits the scroll content ends at the bar's bottom edge, so nothing reserves the floating bar's height (about 75 pt) at the end of the list, although the bar sits in a `safeAreaInset` in `Lamis/RootView.swift`
   - **Cause found:** a `NavigationStack` (Home, My Habits, Friends, and Settings pushed from Home) doesn't pass the bar's `safeAreaInset` (or `safeAreaPadding`) on to its scroll views
   - *Fixed 2026-12-11 (approved), uncommitted:* `Lamis/RootView.swift` measures the bar and gives the pages' scroll content its height plus 12 pt as a bottom `contentMargins` (none on My Star, which gets the inset directly, or while a pushed screen hides the bar). Sheets and covers that scroll and open from a page reset it with `.withoutTabBarRoom()` (`Lamis/TabSwitchTransition.swift`, applied in Add/Edit Habit and the intro replay). No teammates' screen files changed.
   - *Verified on the simulator (Arabic and English, default and XXXL text):* last row clears the bar by about 43 pt on Home, 28 on My Habits, 42 on Settings, 38 to 41 on Friends (intro page, no iCloud); all tappable. My Star unchanged (14 pt; at XXXL its card ends about 2 pt above the bar, not covered). Add Habit's bottom gap is normal (42 pt). Tab labels don't clip at XXXL. 208/208 tests.
   - *Still to check on the iPhone:* Friends with iCloud (journeys, waiting lists, invite button) at full scroll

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
  - explaining notifications before iOS asks: *implemented 2026-12-11 (`Lamis/NotificationExplanation.swift`). Nujaima explains, then iOS asks only after "Allow". It appears only when saving a habit with its reminder on, or starting or joining a journey; "Not now" is remembered (changed 2026-12-11, approved, uncommitted): after it, new habits and journeys don't show the explanation again; only turning a habit's reminder on or tapping «الإشعارات» in Settings does (Settings opens the iPhone's notification settings once iOS has asked). Background scheduling and arriving encouragements no longer ask. Unit-tested; device check pending.*
  - the missed-day screen fix (language mixing, cut-off names, plural): *implemented 2026-12-11: one name per line, a count-aware title (عادة / عادتين / ٣ عادات / ١١ عادة), and nothing is cut off; unit-tested, visual check pending*
  - an English layout pass
  - **optional habit after unlocking a star** (see [the issue below](#open-ux-issue-optional-habit-after-unlocking-a-star))
  - invite-code fix: *done and committed 2026-12-11 (`Lamis/InviteValidity.swift`, `Shared/SharedJourneys.swift`). Missing, cancelled or expired codes are refused before any journey data is read; cancelling deletes the public invite; the inviter's refresh removes their own cancelled or expired public invites. Limitation: enforced by the app, not a server. Private-sharing redesign recorded for later. Unit-tested; device check pending.*
- **B, guided onboarding:** constellation progress indicator, an interactive "light your first star", first-habit suggestions.
  *2026-12-12, changed by Lamis: the guided onboarding is no longer used; the original onboarding (`OnboardingView` → `WelcomeView` → star screen → Add Habit) is back, with the constellation indicator (`Lamis/OnboardingProgress.swift`) in place of its page dots. The first-habit suggestions stay. `Lamis/GuidedOnboarding.swift` is kept in the project, unused.*
  *Implemented and committed 2026-12-11: the new guided flow `Lamis/GuidedOnboarding.swift` replaces the old onboarding (welcome, theme unchanged, name, light your first star, choose your star, first habit); constellation progress indicator `Lamis/OnboardingProgress.swift`; suggestion chips in Add Habit (`Lamis/HabitSuggestions.swift`). The old `OnboardingView` and `WelcomeView` are kept unused (Ghala's files; removing them is Lamis's decision). Unit-tested; device check pending.*
- **C, discovery:** short tips after onboarding (TipKit), a finishing moment and Replay intro.
  *2026-12-12, changed by Lamis: the finishing moment belonged to the guided onboarding and is no longer used (`Lamis/OnboardingFinish.swift` kept, unused); the first habit ends with the original "Habit saved" message again. The two tips stay. The Settings intro replay was first removed with the guided onboarding (in build 1.0 (10)), then restored at Lamis's request on 2026-12-12 for the original intro: Settings → About Wahj → «شوف التعريف مرة ثانية» opens `WelcomeView` in replay mode (Najima's welcome and how stars work, with the constellation indicator; Skip and «تم» return to Settings; no look, name, star or first-habit steps; nothing is reset or saved). Not yet in a TestFlight build.*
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

*DONE (2026-12-12; implemented 2026-12-11 to 2026-12-12, build 1.0 (11) checked on Lamis's device). Follow-up validation is tracked under Phase 5 and [Pending Items](#pending-items). Within the current design direction (purple foundation, no redesign).*

*Status:*
- *Colours (items 1, 2):* the pink accent is replaced by Saudi Khuzama, the purples stay, gold stays for stars, points and rewards. Values and contrast in [Design and Colors](#design-and-colors). Implemented in the Color Sets; source-checked by a unit test.
- *Najima (item 3):* moves along her orbit wherever she appears inside it: sign-in, onboarding (welcome and name), missed-day screen (built into `StarOrbit`: a small ellipse with the ring's tilt, 14 s, in step with the planet; Reduce Motion keeps her still).
- *Navy removed (item 4):* only Purple is left; a saved or synced "navy" opens in Purple; the look choice is light / dark (Settings) and the original onboarding's own System / Light / Dark cards.
- *Guidance (item 5):* the redesign is paused (Lamis, 2026-12-11: no step-by-step tutorial for adults). At her request the original onboarding is back with one visual change, the constellation step indicator.
- *Home (Lamis's adjustments only):* greeting, constellation card and habit list unchanged; Najima's habits-left word beside the flame streak («باقي لك عادتين» / "2 habits left", today only); a full / half / empty star on each day tile (from that day's habits, display only); the selected day in Khuzama instead of the bright cream. The Home redesign previews stay on hold and preview-only (not in the repository).
- *Missed-day screen:* shared orbit with sad Najima; missed habits as clouded stars instead of a pink list.
- *Arabic copy review:* about 30 strings made natural and consistent (spelling, everyday Saudi instead of formal Arabic, «اختار» and «هذي» throughout, a Friends note that wrongly mentioned studying, the journey-finished alert, notification lines).
- *Accessibility:* decorative icons in the Friends waiting-journey row are hidden from VoiceOver.
- *Device checks:* pending, see [Pending Items](#pending-items).

1. Slightly refine the existing theme so it works better with purple.

   *Also planned for Phase 4 (2026-12-11): the full Arabic copy review in batches, in everyday Saudi Arabic (the approved Sabbah-style voice).*

2. Adjust the pink so it complements the purple instead of competing with it.
3. Improve the home-screen star so it looks integrated with its orbit.
4. **Remove the Navy theme** (decided by Lamis on 2026-12-11; done together with the other theme refinements). A small, contained change:
   - remove the Navy option from theme selection (onboarding and Settings), and the selection path that only exists for it
   - remove the references that become unnecessary: the Navy branch of the color theme (`Lamis/ColorThemeTrait.swift`, `Shared/AppTheme.swift`, `Shared/Theme.swift`) and the `Navy…` color sets in `Wahj/Assets.xcassets`
   - check every other file that mentions Navy (13 app files today, some of them teammates'; their files stay theirs) and the affected tests (`AccountRestorationTests`, `ProfileClockTests`)
   - keep Purple, light and dark, working exactly as they are
   - no migration needed (Wahj isn't published), but a synced profile that still says "navy" must simply open in Purple
5. **Give the guidance a Wahj identity** (added 2026-12-11). Lamis likes the existing guidance (the guided onboarding, the tips and the finishing moment) and wants its structure and usefulness kept. The problem is only that it doesn't feel like Wahj yet. Restyle it with Wahj's celestial language: stars, constellations and subtle orbital details (for example, tips framed like a small constellation card, the step indicator as a constellation, Najima in her orbit where she appears). Don't remove or rewrite guidance content unless it's necessary, and show it as a preview first, like the other Phase 4 references.

### Phase 5 Plan

*In progress since Lamis's device test of build 1.0 (11) (2026-12-12). Added 2026-12-11.*

- **Next TestFlight build** with the follow-up changes made after build 11 (none of them is in build 11): the gender-question fix, the Friends pending-invite fix, the duration selector without + / −, and the approved in-app Privacy Policy and Terms. Then targeted device checks of those changes.
- **Follow-up validation** carried over from Phases 3 and 4: Friends with two Apple Accounts (**not verified**), remaining group feedback, Settings, the missed-day screen, light and dark with the Khuzama palette, a full English pass, and a regression pass on the release build.
- **Web privacy policy:** review and publish `netlify/drafts/privacy.html` (not published).
- **Done on 2026-12-13:**
  - **Constellation points fix:** a completion now gives its 5 points to the constellation chosen now, not the one chosen when the habit was created (the chosen star, e.g. العقرب, had stopped lighting up). Tested across all ten constellations (`WahjTests/StarProgressionTests.swift`).
  - **Daily greetings:** good morning at 9:00 and good evening at 8 PM every day, with or without habits; one of each per day; the user's reminders keep priority within iOS's limit (`WahjTests/DailyGreetingTests.swift`).
  - **Release build 1.0 for App Store submission** archived from the final commit and uploaded (see [TestFlight](#testflight)).
  - **New app icon** (approved by Lamis) in the project: `AppIcon` (light, dark and a grayscale tinted version), the Mac sizes, `InviteIcon` (shared with invites) and `docs/app-icon.png`. Not yet in a TestFlight build. The supplied source was a 748 × 748 JPEG, resampled to the required 1024 × 1024 without other changes; a higher-resolution original export would replace it without any other change.
  - **App Store screenshots prepared** (not uploaded), Arabic and English, see [Readiness Checklists](#readiness-checklists).
  - **App Store Connect:** age rating 4+, Content Rights, and the standard Apple License Agreement set by Lamis.
- The App Store requirements in [Readiness Checklists](#readiness-checklists), then App Store submission.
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
| Project identity | A habit app where completed habits earn stars that build real constellations. Purple space theme with a Saudi Khuzama accent and starlight gold (Navy removed in Phase 4), Nujaima the star mascot, constellation artwork. No emojis anywhere |
| Architecture | SwiftUI. `Wahj/ContentView.swift` handles sign-in, then `Wahj/SignedInRootView.swift` shows the original onboarding (ذكر / أنثى and name, welcome pages with the constellation step indicator, choose a star, first habit), then `Lamis/RootView.swift` shows the tabs (Home, My Habits, My Sky, Friends). Settings opens from the gear button (`Wahj/AccountMenu.swift`, `Lamis/SettingsView.swift`). Data: SwiftData plus CloudKit (`Lamis/Persistence/`), Friends in `Shared/SharedJourneys.swift`. Revocation backend in `netlify/` |
| Language support | Arabic (RTL, default) and English (LTR), chosen in Wahj (`Lamis/AppLanguage.swift`), applied live with `appLayoutDirection`. All strings are in `Wahj/Localizable.xcstrings`. Check both directions for every UI change |
| Branch rules | App Store work only on `app-store`; Academy work (`main`, `integration/*`) stays separate and is never merged or pushed to |
| Phase 1 and 2 | Both **CLOSED** on 2026-12-10. Phase 1's Friends two-account test is deferred: **NOT VERIFIED** (no second usable Apple Account available). Don't repeat completed tests unless an issue requires it |
| Git state (2026-12-12) | `app-store` and `origin/app-store`: Phase 3 (`2ca0e93`), the Phase 3–4 completion and the final round (`30d0c20`, build 1.0 (11)) are committed and pushed. Preview-only Phase 4 reference files stay on Lamis's Mac, out of the repository. Not committed: `netlify/drafts/privacy.html` (awaiting review). Never commit: the local `.dev` configuration (`Wahj.xcodeproj/project.xcproj`), `xcshareddata/xcodecloud/`, and the dev app's display name that Debug builds write into `Wahj/InfoPlist.xcstrings` («وهج Dev»; restore that file before committing) |
| UX review | Based on two reference recordings of another habit app (onboarding and first use, plus Settings), used as inspiration only, never copied |
| Workflow | Analyze first, present recommendations, wait for Lamis's approval, then implement in approved stages. No commits, pushes, deploys, TestFlight or Production changes without explicit approval |

### Decisions Already Made

- Purple is Wahj's only theme (Navy removed in Phase 4, 2026-12-11). The accent is Saudi Khuzama (pink removed, 2026-12-12); gold stays for stars, points and rewards.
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
- New screens, UI elements, onboarding changes and visual additions use the **Purple theme with the Khuzama accent** as the design baseline, no unnecessary palette growth.
- Onboarding: the original flow with the constellation step indicator (2026-12-12). The guided onboarding and its finishing moment are stopped; the two tips and habit ideas stay. Settings can replay the original intro (welcome and how stars work) for any user. The guidance identity redesign is paused until Lamis gives a new direction.
- Home: only Lamis's specific adjustments; the Home redesign previews are on hold.
- Arabic addresses the person as ذكر or أنثى, chosen at the start of onboarding and changeable in Settings; never guessed. Until it's chosen, notifications use wording that fits both, and screens use the masculine form. English is unchanged. Saved on the iPhone only.
- Privacy Policy and Terms of Use are pages inside Wahj, in the app's language only; no outside websites. Contact Us opens an email with the fixed subject «وهج | Wahj» and an editable body; the address isn't shown in Settings.
- Phases 3 and 4 are DONE (2026-12-12). Phase 5 started on 2026-12-12 after Lamis's device test of build 1.0 (11).

### Pending Items

- Friends two-account test: NOT VERIFIED, needs a second Apple Account.
- Reminder timing rules: provisional, awaiting a decision.
- Whether the monthly streak restore follows the Hijri or Gregorian month: last recorded as open (2026-12-03), current status unknown.
- Web privacy policy: live at https://wahj.link/privacy (Arabic). An English version is still needed for the English listing. The landing page https://wahj.link still says «قريبا على App Store».
- **Build 1.0 (11) device test (Lamis, 2026-12-12).** Passed:
  1. onboarding, including ذكر / أنثى and the تخطي options
  2. Home navigation
  3. habit creation and habit-related flows
  4. progress and constellation screens
  5. existing data kept after updating to build 11
  6. notifications (passed, per Lamis's verification decision)
- **Found in that test and fixed after it:**
  1. the ذكر / أنثى question appeared again on Home after choosing in onboarding (`Lamis/RootView.swift`, `Lamis/UserGender.swift`): fixed; Lamis confirmed Home no longer asks again (2026-12-12). Not in build 11; to be checked on the next TestFlight build
  2. an accepted invite stayed under "Invites not accepted yet" on the sender's phone (`Shared/SharedJourneys.swift`, `Mays/friend.swift`): implemented in code, **awaiting verification with two accounts**
- **Duration selector:** the + / − buttons were removed after build 11; the duration list and the tap-to-choose wheel are unchanged (`Wahj/AddHabitView.swift`). Awaiting the next build.
- **Privacy Policy and Terms of Use:** reviewed and **approved** by Lamis; shortened, formal Arabic (no diacritics) and matching English, numbered sections, a last-updated date and a tappable support email were applied in `Lamis/LegalPages.swift` (not yet in a build).
- **Follow-up validation (Phase 5):** the gender-question fix, the invite fix, the duration selector and the legal pages on the next TestFlight build; Friends with two accounts after the invite fix; remaining group feedback; Settings, missed-day screen, light and dark, and a full English pass.
- **Decisions for Lamis:** the email subject «وهج | Wahj»; ذكر / أنثى saved per iPhone (a new iPhone asks again). The Terms deliberately have no governing-law or liability clause.
- **Decision for Lamis:** dark mode uses Khuzama's light tint #C6A7E6 as the accent (with dark text), instead of the preview's dark button fill #744793 with white text, because #744793 gave selected states only 1.65:1 against the cards. Both values are from the approved palette; confirm or ask for the deep fill.
- #10 (value pages before sign-in): deferred. #11 (masculine/feminine forms of address): done in 1.0 (11).
- Phases 3 and 4: DONE. Phase 5: in progress; next is one TestFlight build with the follow-up changes, then targeted device checks (see [Phase 5 Plan](#phase-5-plan)).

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
