# Changelog

All notable changes to NotchFlow are documented here. Version numbers follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Planned

- Sparkle 2.11 hardening: `sparkle:bundleIdentifier` in the update feed with `SURequireFeedBundleIdentifier`, and `SUAllowsPackageUpdates` turned off

## [1.0.51] - 2026-12-21

### Security

- Sparkle, the updater inside NotchFlow, is now 2.11.0 instead of 2.9.4. That closes CVE-2026-115568, CVE-2026-137938, CVE-2026-137939 and GHSA-rw5q-p75w-q253

### Fixed

- Dropping a file on the shelf no longer deletes an earlier drop with the same name. Dropping a shelf file onto the shelf again no longer deletes it. Once the original was gone, the shelf held the only copy

## [1.0.50] - 2026-12-19

### Security

- The Agents tab shows the whole command before you allow it. It used to shorten some commands to a file name, for example `/bin/rm -rf /Users/me/Documents` to `Documents`. A long command scrolls, and Allow turns on once you have reached its end
- The island's wings no longer have Allow / Deny, because they cannot show the command. Click them to open the prompt
- Prompts for MCP tools, file edits and other tools show all their arguments, not only the tool name or path. Very long arguments are cut with a note saying how much is missing
- Invisible and text-direction characters in a command are written out, such as ⟨U+202E⟩, so it cannot pass for a different one

## [1.0.49] - 2026-11-10

### Changed

- The Agents tab lists sessions waiting for you first, with the command and Allow / Deny, then running sessions, with usage limits below
- A permission prompt that arrives while the island is open keeps it open on the Agents tab instead of folding it away
- Resting the pointer on the notch for a moment during a prompt opens the Agents tab with the prompt on top; a quick click on the wing's Allow / Deny still works

## [1.0.48] - 2026-11-10

### Added

- More coding agents in the notch: Codex CLI, GitHub Copilot CLI and Qwen Code (with Allow / Deny from the notch), plus Gemini CLI, OpenCode, Kilo Code, Crush and Factory Droid (status, and a pulse when they wait for you)
- Settings → Integrations lists the agents found on this Mac with a toggle each, Connect and Disconnect. Disconnect removes only NotchFlow's entries and keeps your own hooks
- Codex asks once to trust the new hook (`/hooks` in Codex)

### Fixed

- The notch no longer keeps opening and closing while Claude Code waits for permission. The prompt stays in the island's wings with Allow and Deny until you answer
- Claude Code's follow-up notification no longer clears a waiting prompt
- NotchFlow no longer switches to Terminal (and to another Space) when an agent asks for permission. The jump button opens the app the agent runs in, such as the Claude app, VS Code or Terminal
- Agent hooks run in about 130 ms instead of 570 ms, and return immediately when NotchFlow is not running

## [1.0.47] - 2026-11-10

### Added

- Volume and brightness levels show in the notch when they change: a speaker or sun symbol and a level bar in the island's wings (General → "Show volume and brightness in the notch", on by default). Brightness reads the built-in display after the brightness keys and needs Accessibility; the macOS indicator still appears as well

### Fixed

- The volume and brightness overlay advertised in earlier versions never appeared; it now follows real changes instead of notifications macOS never sends

## [1.0.46] - 2026-11-10

### Added

- NotchFlow runs on every Mac. On a Mac mini, Mac Studio, iMac or any display without a notch, the island is a small capsule in the middle of the menu bar that opens on hover
- General settings: where the island sits on displays without a notch (Top center, Show on hover only, Off) and which display shows it. Existing installs on a notched MacBook keep the hover-only behaviour on external displays
- Camera Mirror finds external and Continuity cameras, and says when no camera is connected

### Changed

- Notification banners are picked up from Notification Center events instead of constant polling, and all Accessibility work runs off the main thread
- Media updates show immediately; artwork and lyrics load per track, are cached, and never carry over to the next song
- Timers, the agent watchdog, mute detection, calendar refresh and the scrubber no longer wake the Mac while idle
- Removed the shelved call detection code

### Fixed

- The app shows in the language you picked; local builds fell back to English
- Calendar month and weekday names follow the app language
- The island follows the pointer to another display right away
- Larger Text display modes keep the notch layout on notched MacBooks

### Security

- Cursor and Grok Bot tokens refreshed by NotchFlow stay in memory and are no longer saved to disk
- The Local API reads whole requests, limits size and time, and refuses requests from web pages
- Agent hooks no longer put the API token on the command line, and connecting agents keeps symlinked or hand-edited Claude, Cursor and Grok config files intact (with a one-time backup)
- Clipboard history skips copies from password managers and transient copies
- Updates use a signed appcast, and release builds are signed with actions pinned to exact versions
- Licenses are matched to their Polar product, and a stale or future-dated validation is checked again

## [1.0.45] - 2026-11-10

### Security

- Cursor hooks no longer approve shell and MCP commands on your behalf. NotchFlow returns no decision, so Cursor's allowlist and Skip/Run prompts work exactly as without NotchFlow
- One Allow in the notch approves only the Claude Code prompt you see. Each request gets its own id, and a second prompt from the same session waits its turn instead of being approved with the first
- Call and notification traces are no longer written to a shared file in /tmp. They log only in debug builds, kept private, and the old file is removed on launch

## [1.0.44] - 2026-11-10

### Fixed

- Licenses no longer drop to Free after the Mac sleeps or starts without a network connection. NotchFlow keeps the last valid license during the 14-day grace period, retries in the background, and checks again after wake
- Licenses are stored in Application Support instead of the Keychain, so local and release builds share them. Existing licenses move over automatically on first launch
- Local builds package the freshly built app instead of an old binary left in the build folder

## [1.0.42] - 2026-11-01

### Fixed

- Claude usage no longer asks for the Keychain password on every action. The Claude Code login is read quietly, and macOS asks only when you refresh usage

## [1.0.40] - 2026-10-29

### Fixed

- Cursor usage limits load again after signing in. Cursor 3.27 stores the login encrypted, and NotchFlow unlocks it from the Keychain instead of treating that sealed value as an expired session

## [1.0.39] - 2026-10-22

### Added

- Usage meters show Cursor's included allowance: two monthly pools on a legacy plan, or one weekly pool on the newer subscription

## [1.0.38] - 2026-10-22

### Added

- Usage meters show how long remains until the Claude and Codex 5-hour and 7-day limits refresh

## [1.0.37] - 2026-10-21

### Added

- Usage meters read the Claude Desktop login already on this Mac when Claude Code has no CLI credential file
- Homepage interactive notch demo

## [1.0.36] - 2026-08-19

### Added

- Agents addon: remaining Claude Code and Codex 5-hour / 7-day usage in the island, using the login already on this Mac

## [1.0.35] - 2026-07-30

### Fixed

- Sparkle updates failing with “improperly signed”: refresh `NotchFlow.dmg` after stapling so the download matches the appcast ed25519 signature

## [1.0.34] - 2026-07-22

### Changed

- Cursor heuristic “waiting” no longer auto-focuses Cursor — notch pulses; tap to jump
- Narrower Cursor attention heuristics (no blanket MCP / unsandboxed-shell alerts)

## [1.0.33] - 2026-07-19

### Fixed

- Hide Premium license prompt in General settings when Premium is already active
- Blank settings window on first open (empty SwiftUI Settings scene)

## [1.0.32] - 2026-07-19

### Added

- Cursor consent-like prompts: auto-jump to Cursor (Vibe Island–style); notch shows jump control instead of Allow/Deny

### Fixed

- Agent left wing no longer clips names like “Cursor” under the notch
- Finished / post-jump Cursor sessions no longer stick on “Working…”

## [1.0.31] - 2026-07-19

### Changed

- Agents idle wing: icon + agent name, typing indicator instead of music equalizer; clears when the agent finishes
- Cursor hooks stay monitor-only — notch Allow/Deny only for real consent prompts (e.g. Claude Code)
- Agents panel buttons restyled to match the island (no system blue CTA)

### Fixed

- Finished Cursor sessions no longer stuck as “Running” / last tool name when `stop` omits conversation id

## [1.0.30] - 2026-07-19

### Fixed

- Release app crash on launch: load SPM resources from `Contents/Resources` (signed `.app` cannot keep the bundle at the app root)
- DMG background alignment: use 600×350 1:1 px→pt so install title is centered in Finder

### Added

- Custom Finder icon on the `.dmg` file and volume icon when mounted
- `Scripts/install_local.sh` to install a local non-notarized build into `/Applications`

## [1.0.29] - 2026-07-19

### Changed

- DMG installer background: light theme with clear arrow and readable Finder labels

## [1.0.28] - 2026-07-19

### Changed

- DMG installer uses the classic drag-to-Applications layout (app + Applications alias, Finder window styling)

## [1.0.27] - 2026-07-19

### Fixed

- CI tests: convert notification catalog tests from Swift Testing to XCTest for Xcode 15.4

## [1.0.26] - 2026-07-19

### Fixed

- Include `assets/AppIcon.png` in the repo so release packaging can generate `AppIcon.icns`

## [1.0.25] - 2026-07-19

### Added

- Proper macOS app icon (`AppIcon.icns`) so Finder, Dock, and system UI no longer show the gray template placeholder

## [1.0.24] - 2026-07-19

### Fixed

- Release build on Xcode 15.4: Agents tab MainActor isolation and Contacts authorization status

## [1.0.23] - 2026-07-19

### Added

- Agents addon: coding agents in the notch (Claude Code, Codex, Cursor, and more) with Allow / Deny
- Website: app notifications in the features showcase, pricing comparison, and privacy notes

### Changed

- Shelved incoming-calls-in-notch: removed from Settings, docs, and runtime (no Continuity capture / ring UI)
- App notifications remain Premium; system-banner dismiss applies to messaging toasts only
- Licensing: separate Polar product / key path for the Agents addon

### Removed

- Calls-in-notch toggle and marketing claims for Continuity call answering in the island

## [1.0.22] - 2026-07-19

### Added

- Timer alert sounds: Clock-app ringtones and system tones, with preview in Settings
- Mute-aware timer alerts: Dock bounce, stronger notch visuals, and Focus banner when output is muted; alert resumes when volume returns
- Mute warning while setting a timer in the Focus tab
- Incoming-call and notification drop banners under the notch
- Notification catalog tests

### Changed

- Stronger finished-timer idle state (pulse until dismissed)
- Call and notification detection / matching improvements

### Fixed

- Timer finish no longer feels silent when the Mac is muted — clear visual + notification fallback

## [1.0.21] - 2026-07-15

### Added

- Notification settings split into **Installed Mac apps** and **Rambox → web apps inside Rambox** (separate toggles for native Telegram vs Telegram in Rambox)
- Settings show only installed native apps; Rambox services listed under the Rambox section with clear subtitles

### Changed

- Notification allowlist uses three independent lists (native, Rambox aggregator, Rambox services) instead of one flat picker
- Clicking a Rambox-delivered notification opens Rambox, not the native app

### Fixed

- Signal and other native messaging apps detected from banner icon label when AX omits the bundle ID
- Rambox web-app notifications pass when only the messaging service is enabled (Rambox toggle not strictly required)
- Legacy notification settings migrated automatically into the new split lists

## [1.0.20] - 2026-07-15

### Added

- Premium notifications: option to close the macOS corner banner once the alert appears in the notch
- README roadmap table (v1.1–v1.3) with shipped vs planned status
- Development roadmap document (`docs/roadmap.md`)

### Changed

- Notification peek: wider right wing sized to sender/body text for readable Messenger/Rambox alerts
- Notification detection: AX event observer for faster banner pickup; slower idle polling when observer is active
- Rambox allowlist: only messaging-like banners pass when Rambox is enabled (not every aggregator banner)

### Fixed

- App notifications no longer mis-attributed to Rambox (e.g. Cursor alerts)
- Notification icon and open target use the real posting app when detected from banner content

## [1.0.19] - 2026-07-14

### Fixed

- CI: shelf drop test keeps source file outside the shelf directory so link/copy does not delete it

## [1.0.18] - 2026-07-14

### Fixed

- CI: normalize temp file paths in shelf pin test (`/var` vs `/private/var`)
- CI: shelf drop-to-pin test uses a debug ingest hook instead of flaky `NSItemProvider` on GitHub Actions

## [1.0.17] - 2026-07-14

### Fixed

- CI: geometry width assertion matches tab-bar minimum layout rules
- CI: shelf drop test uses explicit `NSItemProvider` file representation (reliable on GitHub Actions)

## [1.0.16] - 2026-07-14

### Fixed

- CI: correct `ClipboardEntry` argument order in `ShelfManagerTests` so `swift test` compiles on GitHub Actions

## [1.0.15] - 2026-07-14

### Added

- Localization: English source UI with Polish, German, Italian, and Spanish translations (String Catalog + `loc()` helper)
- Language picker in Settings → General (per-app override via `AppleLanguages`, relaunch on change)
- App brand icons in notification settings when apps are not installed; fixed Rambox bundle ID (`com.rambox`)
- `generate_localizations.py` script and localization completeness test

### Changed

- Settings detail panes use grouped form layout with section footers (cleaner spacing and hierarchy)
- Settings window reliably comes to the foreground when opened from the menu bar
- Media idle state label localized (“Not Playing” → e.g. “Brak odtwarzania” in Polish)
- Call/notification banner keyword detection extended for de/it/es system languages

## [1.0.14] - 2026-07-14

### Changed

- Website: redesigned feature mockups (music, calendar, shelf), trust pills, hero badge, and “Works in the background” visual
- Website: Google Analytics 4 (`G-2G5766758K`) with GDPR Consent Mode v2 — loads only after consent
- Website: event tracking (downloads, checkout, CTA, outbound links, screenshot tabs, scroll depth, theme toggle)
- Website: `site_language` (`en`/`pl`) on all analytics events for EN/PL reporting in GA4

## [1.0.13] - 2026-07-14

### Changed

- Settings: version and “Check for updates” moved to the left sidebar footer
- Settings window comes to the foreground when opened (including from full-screen apps)

## [1.0.12] - 2026-07-14

### Changed

- Require a notched MacBook at launch; show an alert and exit on unsupported Macs
- Clarify website FAQ and docs: external displays supported only with a notched MacBook host

## [1.0] - 2026-07-12

### Added

- Notch island with hover-to-expand on the built-in notched display; follows the cursor on external displays when attached to a notched MacBook
- Media controls for Spotify and Apple Music (play/pause, seek, artwork, idle wings)
- Live Activities in idle notch (incoming/active calls, app notifications, focus timer, media wings)
- Floating shelf with APFS hard-link storage and drag-and-drop on the island
- Quick notes (5 free / unlimited premium)
- Clipboard history with opt-in monitoring (5 free / 50 premium)
- Calendar month grid with upcoming events preview and open-in-Calendar actions
- Custom volume and brightness HUD overlays
- Camera mirror tab (premium)
- App blacklist settings panel (hide island for selected apps, premium)
- Lyrics snippet display in the media player (premium, opt-in via Privacy settings)
- Premium licensing via Polar (annual & lifetime)
- Sparkle auto-updates on official signed builds
- Local HTTP API and Raycast extension
- URL scheme deeplinks (`notchflow://`)
- Terms of service, privacy policy, and GDPR-compliant analytics on the website
- GPL-3.0 public source release

### Changed

- Website redesign with refreshed screenshots and hero
- Settings window uses NavigationSplitView
- Clipboard search is premium-only (free tier shows locked state)
- Hover-to-expand waits 220 ms so quick clicks in the menu bar reach apps below
- Island height adapts dynamically to tab content; premium height slider applies to clipboard only
- Premium payments and license keys via Polar (Merchant of Record)
- Shelf drag-out restored on file icons without breaking open-on-click

### Fixed

- Calendar layout clipping with multiple day events and dynamic panel height
- False file-drop chrome when switching tabs (stale drag pasteboard, `onDrop` targeting)
- Shelf file opening after pinning temporary copies (bookmarks no longer point at deleted files)
- Menu bar icon and hover detection
- Screenshot display artifacts on the marketing site

[1.0]: https://github.com/Tymcio/notchflow/releases/tag/v1.0
