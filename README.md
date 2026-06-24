# FocusTime

A native macOS Pomodoro timer that lives in your menu bar. Built with **SwiftUI**
and **SwiftData** as a portfolio-quality starter project for iOS/macOS developers.

![Platform](https://img.shields.io/badge/platform-macOS%2014%2B-blue)
![Swift](https://img.shields.io/badge/Swift-6-orange)

## Features

- ⏱️ **Pomodoro cycle** — focus → short break → long break, with automatic advance.
- 🍫 **Menu bar** — live countdown in the menu bar with quick start / pause / skip.
- ⚙️ **Custom durations** — configure focus, break lengths, and the long-break cadence.
- 🔔 **Notifications + sound** — get alerted (and chimed) at every phase change.
- 📊 **Stats** — today's count, current daily streak, and a 7-day chart (Swift Charts),
  persisted with SwiftData.
- 🌗 **Light/dark mode**, keyboard shortcuts (Space = start/pause, R = reset),
  and VoiceOver labels.

## Requirements

- macOS 14.0+
- Xcode 16+ (developed against Xcode 26)
- [XcodeGen](https://github.com/yonyz/XcodeGen) (`brew install xcodegen`) — the
  `.xcodeproj` is generated from `project.yml` and is **not** committed.

## Getting started

```bash
# Generate the Xcode project from project.yml
xcodegen generate

# Open in Xcode
open FocusTime.xcodeproj

# …or build & test from the command line
xcodebuild -scheme FocusTime -destination 'platform=macOS' build
xcodebuild -scheme FocusTime -destination 'platform=macOS' test
```

## Project structure

```
FocusTime/
├── FocusTimeApp.swift     # App entry: MenuBarExtra + Window + Settings scenes
├── Models/                # Phase, FocusSession (SwiftData), Stats (pure functions)
├── Engine/TimerEngine.swift  # @Observable Pomodoro state machine
├── Settings/AppSettings.swift # @AppStorage-backed preferences
├── Services/              # NotificationService
└── Views/                 # Timer, MenuBar, Settings, Stats
FocusTimeTests/            # Swift Testing unit tests (engine + stats)
```

## How it's built (notes for learners)

- **Accurate timing:** the engine stores an absolute end `Date` and recomputes the
  remaining time each tick, so the countdown stays correct even if the Mac sleeps.
- **Testable core:** phase transitions and stats are pure functions, unit-tested
  without any UI or database.
- **Persistence split:** lightweight preferences use `UserDefaults`; queryable
  session history uses SwiftData.

## Ideas for v2

- Per-session task labels, iCloud sync, Focus-mode integration, weekly/monthly stats.

## License

MIT — see [LICENSE](LICENSE).
