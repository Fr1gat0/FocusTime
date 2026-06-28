# FocusTime

A native macOS Pomodoro timer that lives in your menu bar. Built with **SwiftUI**
and **SwiftData** as a portfolio-quality starter project for iOS/macOS developers.

[![CI](https://github.com/Fr1gat0/FocusTime/actions/workflows/ci.yml/badge.svg)](https://github.com/Fr1gat0/FocusTime/actions/workflows/ci.yml)
![Platform](https://img.shields.io/badge/platform-macOS%2014%2B-blue)
![Swift](https://img.shields.io/badge/Swift-6-orange)

## Screenshots

| Timer | Insights | Projects |
|:---:|:---:|:---:|
| ![Timer](docs/screenshots/timer.png) | ![Insights](docs/screenshots/stats.png) | ![Projects](docs/screenshots/projects.png) |

## Features

- ⏱️ **Pomodoro cycle** — focus → short break → long break, with automatic advance.
- 🍫 **Menu bar** — animated progress ring in the menu bar with quick start / pause / skip.
- 📁 **Projects** — tag each focus session with a project + note; manage projects with colors.
- ⚙️ **Custom durations** — configure focus, break lengths, and the long-break cadence.
- 🔔 **Notifications + sound** — get alerted (and chimed) at every phase change.
- 📊 **Insights** — daily goal ring, current & longest streak, total focus time, a 7-day
  chart, a 12-week contribution heatmap, and a per-project breakdown (Swift Charts +
  SwiftData).
- 🖥️ **Native macOS** — launch at login, a configurable global start/pause hotkey, and
  keep-display-awake during focus.
- 🌗 **Light/dark mode**, keyboard shortcuts (Space = start/pause, R = reset),
  and VoiceOver labels.

## Requirements

- macOS 14.0+
- Xcode 16+ (developed against Xcode 26)
- [XcodeGen](https://github.com/yonyz/XcodeGen) (`brew install xcodegen`) — the
  `.xcodeproj` is generated from `project.yml` and is **not** committed.
- One Swift package dependency, resolved automatically:
  [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) (global hotkey).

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

## Continuous integration

GitHub Actions ([`.github/workflows/ci.yml`](.github/workflows/ci.yml)) runs on every
push and pull request to `main`:

- **Build & Test** — generates the project with XcodeGen and runs the full test suite.
- **Release build** — on a version tag (`vX.Y.Z`) or a manual run, builds the Release
  configuration, zips `FocusTime.app`, uploads it as a workflow artifact, and (for tags)
  publishes a GitHub Release with the zip attached.

Cut a release:

```bash
git tag v1.0.0
git push origin v1.0.0
```

## Ideas for v2

- Per-session task labels, iCloud sync, Focus-mode integration, weekly/monthly stats.

## License

MIT — see [LICENSE](LICENSE).
