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

**Contents:** [About](#about) · [Features](#features) · [Technical Overview](#tech-stack) · [Getting Started](#getting-started) · [Design](#design) · [Future Work](#future-work) · [Team](#team)

## Screenshots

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

## About

**Challenge:** Help people who struggle with daily routines stay motivated and complete their daily tasks consistently.

**Our answer:** Wahj turns daily tasks into a game for young adults and busy people. Other habit apps only track habits. Wahj adds streaks, rewards and friends, so doing your habits feels rewarding and not like a chore.

## Features

- Mark a habit as done once a day to earn 5 points; 100 points light up a constellation.
- Ten constellations: Little Dipper, Big Dipper, Cassiopeia, Orion, Scorpius, Draco, Suhail, Al-Thurayya, Al-Mirzam and Al-Simak. Completing one opens the next.
- Daily streaks, with one monthly restore that forgives a whole missed day across your habits.
- Create habits with an icon, days, a duration and reminders (several a day if you like).
- Do habits with friends: invite them with a link or code from the iOS share sheet, follow your shared star together and see each other's progress.
- Encourage friends once a day.
- Explore your personal sky and completed constellations in My Sky.
- Arabic (right-to-left) and English, light and dark mode, Purple and Navy themes.

## Tech stack

- **Swift** and **SwiftUI** — the app and its interface.
- **SwiftData** — personal habits, completions and settings, synced through the user's private iCloud database (CloudKit).
- **CloudKit** — Friends: each member's shared journey zone (CloudKit sharing), invites in the public database, change notifications.
- **Sign in with Apple** — the account.
- **UserNotifications** — habit reminders and encouragement notifications.
- **Universal Links** (Associated Domains) — invite links that open Wahj directly.
- **Swift Testing** — automated tests in `WahjTests`.
- **Color Sets** in the asset catalog for light and dark mode and both themes.

## Privacy

Wahj uses Apple's platform services for its data and synchronization features.

- Personal habit information and progress are managed by the app's data storage system.
- Cloud synchronization and shared habit features use Apple's cloud infrastructure.
- Habit reminders are scheduled through local notifications.
- Shared habit information is used to support collaboration and progress between friends.

## Getting started

**Requirements:** Xcode 27 or later and an iPhone or simulator running iOS 17.0 or later. iCloud sync and Friends need a device (or simulator) signed in to iCloud; signing needs an Apple Developer team with the iCloud, Sign in with Apple and Associated Domains capabilities.

```bash
git clone https://github.com/xtvkyx/wahj.git
cd wahj
git checkout app-store
```

Open `Wahj.xcodeproj` in Xcode, select an iPhone simulator or connected device, and press **Cmd + R**. Run the tests with **Cmd + U**.

## Project structure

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

## Design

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

## Future Work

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

## Team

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

## Current Development

**Lamis Al-Jabli — Developer & Maintainer**

Continuing development and maintenance of Wahj following the original collaborative project, with a focus on improving the app, transitioning its data infrastructure to Apple's ecosystem, testing, performance improvements, and preparing for App Store release.

- [GitHub](https://github.com/xtvkyx)
- [LinkedIn](https://www.linkedin.com/in/lamis-aljabli/)

---

*Wahj is currently being prepared for its App Store release.*
