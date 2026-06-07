# race-analysis — CLAUDE.md

## What this project is

**Technique Replay** — an iOS app (Swift/SwiftUI) that lets competitive swimmers upload phone-recorded race footage and receive automated performance metrics + AI-generated coaching feedback.

App display name: **Technique Replay**  
Xcode project: `race-analysis.xcodeproj`  
Main target: `RaceAnalysis`  
Minimum iOS: **17.0** (iPhone 12+, A14 chip required for Vision framework)

## Key decisions already made

- AI provider: **OpenAI GPT-4o mini** (not Claude)
- Backend: **Supabase** (Auth + PostgreSQL + Storage) — not set up yet, needs Phase 0
- Payments: **StoreKit 2** direct (RevenueCat deferred)
- "Should Have" PRD items are **out of scope for MVP**
- Event types MVP scope: **50 Free, 100 Free, 200 Free** only
- Benchmark thresholds are **placeholders** — Christopher will supply expert values later
- iOS 17 minimum (bumped from PRD's 16) to use `@Observable` and avoid CoreData

## Project structure

```
race-analysis/
├── App/            ← AppState (@Observable), MainTabView, TechniqueReplayApp entry
├── Config/         ← AppConfig (constants: API, storage, paywall, processing limits)
├── Design/
│   ├── Components/ ← PrimaryButton, SecondaryButton, GlassPanel, ConfidenceBadge, MetricCard
│   ├── Extensions/ ← ConfidenceLevel+Design (color/icon per confidence level)
│   └── DesignTokens.swift ← Colors, Typography, Spacing, Radius
├── Features/
│   ├── Library/    ← LibraryView (analysis history list)
│   ├── Onboarding/ ← OnboardingView (camera guide + pool calibration)
│   ├── Settings/   ← SettingsView (pool preference, account, legal)
│   └── Upload/     ← UploadView (video import, event type selector)
├── Models/         ← Analysis, SwimMetrics, LengthMetrics, ConfidenceLevel, EventType, PoolLength, UserProfile
├── Resources/      ← Info.plist, Assets.xcassets
├── Services/
│   └── Auth/       ← AuthServiceProtocol + MockAuthService (Supabase plugs in here)
├── Tests/          ← 37 unit tests (models, metric math, paywall logic)
├── UITests/
├── docs/           ← PRD (Race Analysis Design.pdf) + Brand doc (Race Analysis idea.pdf)
├── PLAN.md         ← Full phased build plan with checkboxes
├── project.yml     ← XcodeGen spec — edit here, run `xcodegen generate` to update .xcodeproj
└── CLAUDE.md       ← this file
```

## Design system

Brand: **Dark mode only**, Navy × Cyan × White. "Training like a pro." Whoop × Strava × F1 telemetry × swimming.

| Token | Value |
|---|---|
| Navy (background) | `#0A1628` |
| Cyan (accent) | `#00D4FF` |
| Surface | `#0F1F38` |
| Text secondary | `#8BA5C2` |

All colors via `DesignTokens.Colors.*`. All fonts via `DesignTokens.Typography.*`. Never hardcode hex or font sizes inline.

## Build commands

```bash
# Regenerate .xcodeproj after editing project.yml
xcodegen generate

# Build for simulator
xcodebuild build -project race-analysis.xcodeproj -scheme RaceAnalysis \
  -destination 'platform=iOS Simulator,name=iPhone 16'

# Run unit tests
xcodebuild test -project race-analysis.xcodeproj -scheme RaceAnalysis \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:RaceAnalysisTests
```

## Phase status

| Phase | Status | Notes |
|---|---|---|
| 0 — Setup | Blocked | Needs Apple Dev account + Supabase project |
| 1 — App shell + design system | Done | 37 tests passing |
| 2 — Auth & onboarding | UI done | Supabase wiring needs Phase 0 |
| 3 — Video import | Not started | |
| 4 — Vision metrics | Not started | Highest risk phase |
| 5 — AI feedback pipeline | Not started | Needs OpenAI key |
| 6 — Results screen | Not started | |
| 7 — Video library | UI stub done | |
| 8 — Paywall / StoreKit 2 | Not started | Needs Apple Dev account |
| 9 — Settings | UI done | |
| 10 — App Store prep | Not started | |

## Key files to know

- `Models/SwimMetrics.swift` — computed properties for total time, avg stroke rate, drop-off, DPS
- `Models/LengthMetrics.swift` — per-length metric math (stroke rate SPM, distance per stroke, drop-off)
- `App/AppState.swift` — single source of truth; injected via `@Environment(AppState.self)`
- `Config/AppConfig.swift` — all magic numbers (max video length, free tier limit, feedback word cap, etc.)
- `project.yml` — source of truth for the Xcode project; never manually edit `.xcodeproj`

## What still needs Phase 0 (human steps)

1. Apple Developer account ($99/year) at developer.apple.com
2. Supabase project — URL + anon key needed before any auth/storage code can run
3. OpenAI API key — needed for Phase 5 feedback pipeline
4. App Store Connect — needed for StoreKit 2 product IDs (Phase 8)

See `PLAN.md` for the full checklist.
