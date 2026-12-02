<p align="center">
  <img src="Marketing/icon-1024.png" width="120" alt="Pigeon icon" />
</p>

<h1 align="center">Pigeon 信鸽</h1>

<p align="center">A native, privacy-first IMAP/SMTP mail client for macOS and iOS.<br/>开源 · 本地优先 · 无中转服务器</p>

<p align="center">
  <a href="README_zh.md">中文说明</a> ·
  <a href="LICENSE">MIT License</a>
</p>

---

Pigeon (信鸽) is a small, fast, fully client-side email app built with SwiftUI. One codebase ships a three-column macOS workspace and a stacked iPhone experience. Everything — accounts, credentials, cache, drafts — stays on your devices; there is no relay, no sync backend, no telemetry.

## Features

- **Multi-account IMAP/SMTP** — add any standard mailbox (Gmail, iCloud, Outlook, Fastmail, self-hosted…), with provider presets that prefill hosts and ports.
- **Workspace built for speed** — folder sidebar, message list with unread state, and a reader pane on macOS; a focused stacked flow on iPhone.
- **Offline cache** — synchronized messages are cached locally (SwiftData) and searchable instantly without a network round-trip.
- **Safe HTML rendering** — WebKit with JavaScript disabled and a strict CSP that blocks remote images/styles/fonts until you explicitly allow them, per message. Links open in your system browser.
- **Compose, reply, forward** — plain-text compose with attachments (drag & drop), quoted reply headers, and debounced local draft autosave with on-disk attachment storage.
- **Credentials in Keychain** — passwords never touch the account JSON; only a reference lives next to the config.
- **Connection testing** — verify IMAP/SMTP auth before saving an account.

## Requirements

- macOS 14+ / iOS 17+
- Xcode 16+ (built against Xcode 27 SDKs on macOS 27; older toolchains should work but are untested)
- [XcodeGen](https://github.com/yonaskolb/XcodeGen)

## Build

```bash
xcodegen generate
open Pigeon.xcodeproj
```

Command-line builds:

```bash
# macOS
xcodebuild -project Pigeon.xcodeproj -scheme Pigeon -destination 'platform=macOS' build

# iOS device
xcodebuild -project Pigeon.xcodeproj -scheme Pigeon -destination 'generic/platform=iOS' build
```

Package tests:

```bash
swift test --package-path packages/MailKit
swift test --package-path packages/PigeonKit
```

## Releases

Every push to `main` runs CI (package tests and an unsigned macOS/iOS build). When it passes, CI bumps the version in `project.yml`, commits the change, creates a `vX.Y.Z` tag, and publishes a GitHub Release with an auto-generated changelog. Pushes to a `pre` branch produce prerelease tags such as `p0.2.0(3)`.

## Architecture

```
Pigeon/
├── Sources/Pigeon/            App entry (macOS window + Settings scene / iOS root)
├── packages/
│   ├── MailKit/               Protocol core: models, MIME building, MailCore2 adapter
│   │   └── Vendor/MailCore2.xcframework
│   └── PigeonKit/            Services (accounts, sessions, sync, cache, drafts, compose)
│                              + SwiftUI views (workspace, list, reader, compose, settings)
└── project.yml                XcodeGen definition (macOS + iOS targets)
```

`MailKit` is UI-free and testable via a `MailSessionServing` protocol; `PigeonKit` builds the app experience on top of it and depends on [LumiUI](https://github.com/lumi-softworks/LumiUI) for design-system components.

## Known limitations

- **Apple Silicon simulator**: the vendored `MailCore2.xcframework` ships `ios-arm64` and `ios-x86_64-simulator` slices but no `ios-arm64-simulator` slice, so iOS builds target devices (or Intel-Mac simulators). Rebuilding the xcframework with an arm64 simulator slice fixes this.
- **No background push** yet — mail is synchronized when the app becomes active (pull-to-refresh / on-open). Push (IMAP IDLE / APNs) is planned.
- **App passwords only** — OAuth2 flows (Gmail/Microsoft) are not implemented; use provider app-specific passwords.
- **No scheduled send / signatures / rules** — minimal by design for v0.1.

## Roadmap

- [ ] OAuth2 (Google / Microsoft)
- [ ] Background sync & notifications
- [ ] Rich-text compose
- [ ] Multiple identities per account
- [ ] Lumi plugin bridge (AI-assisted triage & reply drafting)

## Third-party notices

See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). MailCore2 is distributed under the BSD 3-Clause license.

## License

[MIT](LICENSE) © 2026 CofficLab
