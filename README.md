<div align="center">

<img src="docs/app-icon.png" width="140" alt="Wahj app icon">

# Wahj (وهج)

**Every habit you complete earns a star. Your stars build real constellations.**

![Swift](https://img.shields.io/badge/Swift-F05138?logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-0A84FF?logo=swift&logoColor=white)
![iOS](https://img.shields.io/badge/iOS_17+-000000?logo=apple&logoColor=white)
![Language](https://img.shields.io/badge/Arabic_·_English-9B6BC0)

A habit-tracking app for iPhone and iPad with a purple space theme, in Arabic and English, light and dark.
Miss a day and your star waits for you instead of going out.

<p align="center">
  <img src="https://img.shields.io/badge/✦_TESTFLIGHT_1.0_(14)-39FF14?style=for-the-badge&labelColor=101014" />
</p>

[wahj.link](https://wahj.link) · [Privacy Policy](https://wahj.link/privacy) · [Support](mailto:wahj.support@gmail.com)

</div>

---

## Progress

| Measure | Progress | |
|---|---|---|
| **Development** | `█████████████████░░░` | **87%** |
| **App Store readiness** | `█████████████████░░░` | **86%** |

An item counts only when it is implemented **and** verified (tested, and checked on a device where that matters). Changes that are implemented but not yet in a TestFlight build, or not yet checked, count as 0.

<details>
<summary><b>Development checklist</b> (87 of 100)</summary>

| Area | Weight | Done | Status |
|---|---:|---:|---|
| Habits: create, edit, complete, points, streaks, monthly restore, reminders | 20 | 18 | Done and used daily; the rule for spreading several reminders a day is still provisional |
| Constellations and My Sky | 10 | 10 | Done, all ten constellations covered by automated tests |
| Account and data: Sign in with Apple, iCloud sync, restore, deletion and revocation | 20 | 20 | Done and checked on a device |
| Friends: create a journey and invite | 5 | 5 | Done |
| Friends: join, shared progress, encouragement (two Apple Accounts) | 10 | 8 | Joining and shared progress checked with two accounts; encouragement notifications can arrive late (see [Known Issues](#known-issues)) |
| Arabic (right to left) | 5 | 5 | Done |
| English (left to right) | 3 | 0 | Implemented; a full English pass on a device is still to do |
| Missed-day screen | 2 | 0 | Implemented and unit-tested; device check still to do |
| Purple theme, light and dark | 5 | 4 | Dark checked on a device; a light-mode pass is still to do |
| Onboarding and first use | 10 | 10 | Checked on a device |
| Settings | 5 | 2 | Implemented; a full device pass is still to do |
| Invite links | 5 | 5 | wahj.link invites checked on a device |

</details>

<details>
<summary><b>App Store readiness checklist</b> (86 of 100)</summary>

| Item | Weight | Done | Status |
|---|---:|---:|---|
| Release build uploads to App Store Connect | 10 | 10 | Done (latest upload 1.0 (15); processing not yet confirmed) |
| CloudKit Production schema | 10 | 8 | Checked; re-check before submitting if record types change |
| Account deletion with Sign in with Apple revocation | 10 | 10 | Done |
| Revocation backend | 5 | 5 | Done |
| Privacy policy: URL and in-app pages | 10 | 5 | Live at wahj.link/privacy; in-app pages still to be checked on a release build |
| Privacy manifest (`PrivacyInfo.xcprivacy`) | 5 | 5 | Done |
| App Privacy answers | 5 | 5 | Done in App Store Connect |
| Store listing (Arabic and English) | 10 | 10 | Done |
| Screenshots (iPhone and iPad) | 10 | 10 | Uploaded |
| Export compliance | 2 | 2 | Done (`ITSAppUsesNonExemptEncryption` = NO) |
| Final device regression on the release build | 10 | 3 | Partly done; a full pass on the build that is submitted is still to do |
| Friends with two Apple Accounts | 5 | 5 | Checked |
| Universal Links on the release domain | 5 | 5 | Checked on wahj.link |
| Notes for App Review | 3 | 3 | Done |

</details>

### Known Issues

Low priority; none of them blocks the release.

- **Encouragement can arrive late.** Encouragement reaches a friend through an iCloud background update. iOS delivers these when it chooses, and not at all while the app is closed from the app switcher, so the notification may only appear when the friend opens Wahj. Each friend can be encouraged once a day.
- **A deleted habit reappeared on one device (Ghaida's).** It could not be reproduced on another device. The likely cause is an older copy of the data coming back from iCloud (for example from a second device). More details are needed before changing the code.
- **Past journeys can be out of reach.** When every journey someone has has ended, Friends shows its introduction, which has no ⋯ menu, so «رحلات سابقة» can't be opened there. Nothing is lost.
- **A friend who deleted their account looks like they never joined.** If that happens before the other person opens Wahj, the journey shows as waiting for its first friend instead of ended.

**For testers of 1.0 (15):** a journey now ends when a friend had joined and no friend is still in it. On the first launch of 1.0 (15), existing journeys whose friends already left end at once: they move to «رحلات سابقة», the remaining habit continues as a personal habit with its points, and open invites for them are cancelled. Everyone testing Friends should be on 1.0 (15); 1.0 (14) and earlier don't end journeys.

---

## Project Status

### Current Release

| | |
|---|---|
| **Version** | 1.0 |
| **Latest TestFlight build** | **1.0 (14)**, from commit `b0f6433` (adds the Friends loading state and notifications without Nujaima's picture to build 13) |
| **App Store Connect** | Version 1.0 is fully set up: listing in Arabic and English, iPhone and 13-inch iPad screenshots, age rating 4+, App Privacy, content rights, Apple's standard licence agreement, review notes, encryption (exempt) |
| **Latest upload** | **1.0 (15)**, uploaded on 16 December 2026 and accepted by Apple; **processing in App Store Connect not yet confirmed**. Built from the same code as commit `ac75e16`; it adds the changes listed under [In Progress](#in-progress), for the team's device testing on production iCloud |
| **Website** | [wahj.link](https://wahj.link): landing page, privacy policy and invite pages |

---

## Contents

| Part | Sections |
|---|---|
| **1. [The App](#the-app)** | [About](#about) · [Screenshots](#screenshots) · [Features](#features) · [Privacy](#privacy) |
| **2. [Project Status](#project-status)** | [Current Release](#current-release) · [Progress](#progress) · [Known Issues](#known-issues) |
| **3. [Roadmap](#roadmap)** | [Completed](#completed) · [In Progress](#in-progress) · [Future Ideas](#future-ideas) |
| **4. [Building Wahj](#building-wahj)** | [Getting Started](#getting-started) · [Tech Stack](#tech-stack) · [Project Structure](#project-structure) · [Design and Colors](#design-and-colors) · [Release Process](#release-process) |
| **5. [Team](#team)** | [Original Team](#original-team) · [Current Development](#current-development) |

---

## The App

### About

**Challenge:** Help people who struggle with daily routines stay motivated and complete their daily tasks consistently.

**Our answer:** Wahj turns daily habits into a game for young adults and busy people. Other habit apps only track habits. Wahj adds stars, constellations, streaks and friends, so doing your habits feels rewarding, not like a chore. Nujaima (نجيمة), Wahj's little star, keeps you company along the way.

### Screenshots

App Store screenshots for version 1.0, from real app captures, in Arabic and English:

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

<details>
<summary><b>Earlier screens by each team member</b> (November 2026, before the final palette)</summary>
<br>
<table>
  <tr>
    <td align="center"><img src="docs/screenshots/welcome.png" width="160"><br><sub><b>Welcome</b><br>Ghala</sub></td>
    <td align="center"><img src="docs/screenshots/appearance.png" width="160"><br><sub><b>Appearance</b><br>Ghala</sub></td>
    <td align="center"><img src="docs/screenshots/star-selection.png" width="160"><br><sub><b>Choose Your Star</b><br>Ghaida</sub></td>
    <td align="center"><img src="docs/screenshots/habit-intro.png" width="160"><br><sub><b>How Stars Work</b><br>Ghaida</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/lujain-home.png" width="160"><br><sub><b>Home</b><br>Lujain</sub></td>
    <td align="center"><img src="docs/screenshots/lujain-my-sky.png" width="160"><br><sub><b>My Sky</b><br>Lujain</sub></td>
    <td align="center"><img src="docs/screenshots/lujain-star-complete.png" width="160"><br><sub><b>Star Complete</b><br>Lujain</sub></td>
    <td align="center"><img src="docs/screenshots/lujain-constellation.png" width="160"><br><sub><b>Constellation</b><br>Lujain</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/My-Habits.png" width="160"><br><sub><b>My Habits</b><br>Lamis</sub></td>
    <td align="center"><img src="docs/screenshots/Add-habits.png" width="160"><br><sub><b>Add Habit</b><br>Ghaida & Lamis</sub></td>
    <td align="center"><img src="docs/screenshots/Missed-habit.png" width="160"><br><sub><b>Missed Habit</b><br>Lamis</sub></td>
    <td align="center"><img src="docs/screenshots/settings.png" width="160"><br><sub><b>Settings</b><br>Lamis</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/mays-friends.png" width="160"><br><sub><b>Friends</b><br>Mays</sub></td>
    <td align="center"><img src="docs/screenshots/mays-choose-constellation.png" width="160"><br><sub><b>Choose a Star</b><br>Mays</sub></td>
    <td align="center"><img src="docs/screenshots/zaha-friends.png" width="160"><br><sub><b>Friends Home</b><br>Zaha</sub></td>
    <td align="center"><img src="docs/screenshots/zaha-start-together.png" width="160"><br><sub><b>Start a Habit Together</b><br>Zaha</sub></td>
  </tr>
</table>
</details>

### Features

- **Habits your way:** choose the days, an icon, how many times a day, how long the journey lasts, and reminder times. Habit ideas help you start.
- **Stars and constellations:** every completed habit earns 5 points; 100 points complete a constellation. Ten constellations (Little Dipper, Big Dipper, Cassiopeia, Orion, Scorpius, Draco, Suhail, Al-Thurayya, Al-Mirzam and Al-Simak) open one after another, and points always go to the constellation you have chosen.
- **Home and My Sky:** today's habits, a week row with a star for each day, your streak, and your sky lighting up as you go.
- **Streaks with kindness:** missed a day? Once a calendar month you can restore it and keep your streak, or start a new one.
- **Friends:** start a habit with a friend using an invite link (wahj.link) or code. You share only that habit and its progress, follow a shared star together and encourage each other once a day.
- **Nujaima's notifications:** reminders at your habit's times, a good-morning and good-evening greeting, and a nudge to keep your streak. Nujaima explains notifications before iOS asks.
- **Personal:** Arabic or English inside the app, masculine or feminine Arabic forms of address, light, dark or matching the iPhone.
- **Your account:** Sign in with Apple or use Wahj without an account; delete your account at any time from Settings.

### Privacy

- No ads, no tracking and no analytics. Wahj never sells data.
- Habits, progress and settings are stored on the device and in the user's own private iCloud database; the Wahj team cannot see them.
- Friends see only the shared habit, its progress, streak and encouragement. Invite details are kept in Wahj's public iCloud database while an invite is active.
- Reminders are scheduled on the device. Encouragement from friends arrives through iCloud.
- Account deletion removes the user's data from the device and iCloud and revokes Sign in with Apple.

Full policy: [wahj.link/privacy](https://wahj.link/privacy) (also inside the app, in Arabic and English, under Settings → About Wahj).

---

## Roadmap

### Completed

- **Migration to Apple:** SwiftData with private iCloud sync, Sign in with Apple, Friends on CloudKit; Firebase removed.
- **Backend and account:** account deletion with Sign in with Apple revocation (a small server function), restoring an account on a new device.
- **Invites and website:** invite links that open Wahj directly (Universal Links), now on wahj.link; the privacy policy is published.
- **First-use experience:** onboarding with ذكر / أنثى and the name, welcome pages with a constellation step indicator, optional first star and first habit, tips and habit ideas.
- **Design:** one purple theme with a Saudi Khuzama (الخزامى) accent and starlight gold, the new app icon, Nujaima moving along her orbit.
- **Habits and stars:** the times-a-day and duration wheels, points always going to the chosen constellation, drawings for all ten constellations.
- **Notifications:** morning and evening greetings in natural Arabic with masculine and feminine forms; reminders always keep priority within iOS's limit.
- **Legal and support:** in-app Privacy Policy and Terms of Use (Arabic and English), Contact Us.
- **Release:** App Store Connect set up for version 1.0, App Store screenshots, TestFlight builds up to 1.0 (14); 1.0 (15) uploaded.

### In Progress

In **1.0 (15)** (uploaded; processing not yet confirmed). They pass their automated tests and wait for the team's device checks:

- **Friends journey page:** a lighter page (the star on its purple sky, a plain member list, one invite line, «تنتظر أول صديق»), with «رحلاتي» and read-only «رحلات سابقة» in the ⋯ menu.
- **Journeys end when no friend is left** (see [Known Issues](#known-issues)): open invites are cancelled; habits, points and history are kept.
- **Launch and loading:** Wahj opens on Home, no longer waits for the iCloud check, and keeps trying to connect Friends when iCloud can't tell the account at launch («نحاول نتصل بـ iCloud»). Shared habits completed meanwhile are sent once Friends connects.
- **Encouragement:** the iCloud push subscription is saved once per account each session.
- **Home:** completed habits move below the unfinished ones; undo puts them back.
- **Star selection and My Sky:** cards stay in place while choosing a star; zoom and pan settle smoothly (My Sky checked by Lamis).
- **Notifications:** one explanation for reminders and encouragement; «نجيمة تستناك», and «ليلتك نور» as an evening title.

### Future Ideas

Not built or approved.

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

## Building Wahj

### Getting Started

**Requirements:** Xcode 27 or later and an iPhone, iPad or simulator running iOS 17.0 or later. iCloud sync and Friends need a device (or simulator) signed in to iCloud. Signing needs an Apple Developer team with the iCloud, Sign in with Apple and Associated Domains capabilities.

```bash
git clone https://github.com/xtvkyx/wahj.git
cd wahj
git checkout app-store
```

Open `Wahj.xcodeproj` in Xcode, select a simulator or connected device, and press **Cmd + R**. Run the tests with **Cmd + U**.

### Tech Stack

- **Swift** and **SwiftUI**: the app and its interface.
- **SwiftData**: personal habits, completions and settings, synced through the user's private iCloud database (CloudKit).
- **CloudKit**: Friends (each member's shared journey zone with CloudKit sharing, invites in the public database, change notifications).
- **Sign in with Apple**: the account, with token revocation on deletion (`netlify/`).
- **UserNotifications**: reminders, greetings and encouragement.
- **Universal Links** (Associated Domains): invite links on wahj.link that open Wahj directly.
- **TipKit**: short tips after onboarding.
- **Swift Testing**: automated tests in `WahjTests`.

### Project Structure

```text
wahj/
├── Lamis/            My Habits, Missed Habit, Settings, habit store, legal pages, reminders, sharing
│   └── Persistence/  SwiftData store and iCloud identity
├── Lujain/           Home, My Sky, first star, completed constellation
├── Mays/             Friends: journey page, choose a star, accept an invite
├── Zaha/             Friends: home, start a habit together
├── Shared/           Theme, backgrounds, tab bar, progress rules, Friends (CloudKit), notifications
├── Wahj/             App entry point, onboarding, Add Habit, star selection, assets and translations
├── WahjTests/        Automated tests (Swift Testing)
├── Config/           Info.plist additions
├── netlify/          Sign in with Apple revocation function
├── docs/             Screenshots, icons and project documentation
└── Wahj.xcodeproj    Xcode project
```

> **Xcode:** the project uses folder references. A new file inside `Wahj/`, `Shared/`, `Lamis/`, `Lujain/`, `Mays/` or `Zaha/` is added to the app automatically (inside `WahjTests/`, to the tests). The only `@main` file is `Wahj/WahjApp.swift`.

> **Text:** all strings are in `Wahj/Localizable.xcstrings`, with Arabic as the source language and English translations. Check both directions (right to left and left to right) for every interface change.

### Design and Colors

- [Figma design](https://www.figma.com/design/mYQ0TEcEO8A8MxJhZ3nzjY/Wahj?node-id=1-1322&t=43R1Los8qkt5NdsL-1)
- [Miro board](https://miro.com/app/board/uXjVELAB1IY=/?share_link_id=136314216548) (research, concept and task planning)

**Palette: purple × Saudi Khuzama (الخزامى) × starlight gold.** The purples are the foundation, Khuzama is the accent, and gold is kept for stars, points and rewards. Colors are Color Sets in `Wahj/Assets.xcassets`, each with a light and a dark value; `Shared/Theme.swift` and `Shared/AppTheme.swift` give them short names. Use the name in code (like `AppTheme.accent`), never a hex value, so every screen follows light and dark mode. The accent Color Set keeps its old name `ThemePink`.

| Role | Name in code | Light | Dark |
|---|---|:---:|:---:|
| Screen background | `Theme.bg` | ![F7F1FB](https://img.shields.io/badge/%20%20%20%20%20%20%20-F7F1FB) `#F7F1FB` | ![33203F](https://img.shields.io/badge/%20%20%20%20%20%20%20-33203F) `#33203F` |
| Cards, rows, tab bar | `Theme.card` | ![EFE6F7](https://img.shields.io/badge/%20%20%20%20%20%20%20-EFE6F7) `#EFE6F7` | ![4B2F5C](https://img.shields.io/badge/%20%20%20%20%20%20%20-4B2F5C) `#4B2F5C` |
| Text fields, softer cards | `AppTheme.field` | ![EFE6F7](https://img.shields.io/badge/%20%20%20%20%20%20%20-EFE6F7) `#EFE6F7` | ![432A52](https://img.shields.io/badge/%20%20%20%20%20%20%20-432A52) `#432A52` |
| Primary purple: constellation cards, sky | `AppTheme.elevated` | ![5E3A86](https://img.shields.io/badge/%20%20%20%20%20%20%20-5E3A86) `#5E3A86` | ![6E3F8A](https://img.shields.io/badge/%20%20%20%20%20%20%20-6E3F8A) `#6E3F8A` |
| **Khuzama accent**: buttons, selected days and chips, toggles, accent icons and text | `Theme.pink` / `AppTheme.accent` (Color Set `ThemePink`) | ![744793](https://img.shields.io/badge/%20%20%20%20%20%20%20-744793) `#744793` | ![C6A7E6](https://img.shields.io/badge/%20%20%20%20%20%20%20-C6A7E6) `#C6A7E6` |
| Text on the accent | `Theme.onAccent` | ![FFFFFF](https://img.shields.io/badge/%20%20%20%20%20%20%20-FFFFFF) `#FFFFFF` | ![33203F](https://img.shields.io/badge/%20%20%20%20%20%20%20-33203F) `#33203F` |
| Solid shadow under accent buttons | `AppTheme.accentShadow` | ![4E2E6B](https://img.shields.io/badge/%20%20%20%20%20%20%20-4E2E6B) `#4E2E6B` | ![4A2C63](https://img.shields.io/badge/%20%20%20%20%20%20%20-4A2C63) `#4A2C63` |
| Selected tab, selected backgrounds (lavender tint) | `Theme.tabActive` | ![E2D4F0](https://img.shields.io/badge/%20%20%20%20%20%20%20-E2D4F0) `#E2D4F0` | ![5B3C78](https://img.shields.io/badge/%20%20%20%20%20%20%20-5B3C78) `#5B3C78` |
| Text and icons | `Theme.text` | ![38204A](https://img.shields.io/badge/%20%20%20%20%20%20%20-38204A) `#38204A` | ![FFF4FD](https://img.shields.io/badge/%20%20%20%20%20%20%20-FFF4FD) `#FFF4FD` |
| Secondary text, captions | `AppTheme.textSecondary` | ![5F4A70](https://img.shields.io/badge/%20%20%20%20%20%20%20-5F4A70) `#5F4A70` | ![DCCDEB](https://img.shields.io/badge/%20%20%20%20%20%20%20-DCCDEB) `#DCCDEB` |
| Borders, inactive states | `Theme.border` | ![D6C6E6](https://img.shields.io/badge/%20%20%20%20%20%20%20-D6C6E6) `#D6C6E6` | ![6A4A7C](https://img.shields.io/badge/%20%20%20%20%20%20%20-6A4A7C) `#6A4A7C` |
| Orbit lines of the space background | `AppTheme.orbit` | ![D6C6E6](https://img.shields.io/badge/%20%20%20%20%20%20%20-D6C6E6) `#D6C6E6` | ![6A417F](https://img.shields.io/badge/%20%20%20%20%20%20%20-6A417F) `#6A417F` |
| Points and streak | `AppTheme.points` | ![8A5A10](https://img.shields.io/badge/%20%20%20%20%20%20%20-8A5A10) `#8A5A10` | ![FBEFC8](https://img.shields.io/badge/%20%20%20%20%20%20%20-FBEFC8) `#FBEFC8` |
| Gold: rewards and achievements | `AppTheme.gold` | ![B7791F](https://img.shields.io/badge/%20%20%20%20%20%20%20-B7791F) `#B7791F` | ![FFEBA6](https://img.shields.io/badge/%20%20%20%20%20%20%20-FFEBA6) `#FFEBA6` |
| Lit stars (starlight) | `Theme.starLit` | ![F2B544](https://img.shields.io/badge/%20%20%20%20%20%20%20-F2B544) `#F2B544` | ![FFD60A](https://img.shields.io/badge/%20%20%20%20%20%20%20-FFD60A) `#FFD60A` |
| Soft cream: selected icon background | `Theme.cream` | ![FFF6D6](https://img.shields.io/badge/%20%20%20%20%20%20%20-FFF6D6) `#FFF6D6` | ![FBEFC8](https://img.shields.io/badge/%20%20%20%20%20%20%20-FBEFC8) `#FBEFC8` |

- Khuzama #744793 is sampled from the Ministry of Culture's reception carpet; no official value is published.
- In dark mode the accent is Khuzama's light tint #C6A7E6 with dark text, because #744793 is too dark on the night purples (1.65:1 against the cards). The tint gives 5.4:1 against the cards.
- The light/dark choice is saved with `@AppStorage("appearance")` and applied in `Wahj/WahjApp.swift`. Wahj has one theme, Purple.

### Release Process

1. Archive the **Release** configuration from a clean checkout of the commit on `app-store` (not a working folder with local Debug settings), with `-allowProvisioningUpdates`.
2. Check the archive: bundle ID `com.Lamis-AlJabli.wahj`, display name «وهج», minimum iOS 17.0, `ITSAppUsesNonExemptEncryption` = NO, privacy manifest present, valid signature.
3. Export with the App Store Connect distribution method (upload destination, Production iCloud). Xcode assigns the next build number.
4. Add the build to TestFlight groups or to the App Store version in App Store Connect.

---

## Team

### Original Team

Wahj was originally developed as a collaborative project during the Apple Developer Academy.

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

**Lamis Al-Jabli: Developer & Maintainer**

Continuing the development and maintenance of Wahj after the original collaborative project: moving its data to Apple's platform, testing, performance, and preparing the App Store release.

- [GitHub](https://github.com/xtvkyx)
- [LinkedIn](https://www.linkedin.com/in/lamis-aljabli/)

The invite website at [wahj.link](https://wahj.link) is maintained by Ghaida.
