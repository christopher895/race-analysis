# Technique Replay — MVP Build Plan

**Platform:** iOS (iPhone-first, iOS 16+, Swift/SwiftUI)  
**AI:** OpenAI GPT-4o mini  
**Backend:** Supabase (Auth + PostgreSQL + Storage)  
**Scope:** 50 Free, 100 Free, 200 Free only at MVP  
**"Should Have" items from PRD:** deferred — not in scope until explicitly unlocked

---

## Phase 0 — Pre-Code Setup (Blocking — do before writing any Swift)

These are manual steps that cannot be automated. Both need to be done once.

- [ ] **0.1** Create Apple Developer account at developer.apple.com ($99/year)
- [ ] **0.2** Create Supabase project at supabase.com — note the project URL and anon key
- [ ] **0.3** Create Supabase DB tables (see schema in Phase 0 notes below)
- [ ] **0.4** Create Supabase Storage bucket: `videos` (private), `thumbnails` (public)
- [ ] **0.5** Get OpenAI API key at platform.openai.com
- [ ] **0.6** Create Xcode project: `TechniqueReplay`, SwiftUI, iOS 16 minimum deployment target
- [ ] **0.7** Add Swift packages: Supabase Swift SDK, OpenAI Swift SDK, Sentry SDK
- [ ] **0.8** Create `.env`-style config file (not committed) for API keys — load via xcconfig

**Supabase schema (Phase 0 reference):**
```sql
-- users table (mirrors Supabase auth.users)
create table profiles (
  id uuid references auth.users primary key,
  display_name text,
  preferred_pool_length text default '25m', -- '25m' | '25yd' | '50m'
  subscription_status text default 'free',  -- 'free' | 'pro'
  analyses_this_month int default 0,
  month_reset_date date,
  created_at timestamptz default now()
);

-- analyses table
create table analyses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references profiles(id) on delete cascade,
  created_at timestamptz default now(),
  event_type text,          -- '50 Free' | '100 Free' | '200 Free'
  pool_length text,         -- '25m' | '25yd' | '50m'
  video_url text,
  thumbnail_url text,
  duration_seconds float,
  metrics jsonb,            -- structured metric output from Vision
  feedback_card text,       -- AI-generated feedback (max 120 words)
  feedback_flagged boolean default false  -- for founder review queue
);
```

---

## Phase 1 — App Shell & Design System

Build the skeleton of the app with correct navigation and the visual identity before any real features.

- [ ] **1.1** Set up tab bar: Library (home), Upload, Profile/Settings
- [ ] **1.2** Create design system file: colors (Navy `#0A1628`, Cyan `#00D4FF`, White), typography, corner radius, shadow tokens
- [ ] **1.3** Dark mode enforced app-wide (no light mode support at MVP)
- [ ] **1.4** Create reusable components: `MetricCard`, `ConfidenceBadge`, `PrimaryButton`, `GlassPanel`
- [ ] **1.5** App icon placeholder (replace pre-launch)
- [ ] **1.6** Launch screen with app name and tagline

---

## Phase 2 — Authentication & Onboarding

- [ ] **2.1** Supabase Auth integration — email/password sign up and sign in
- [ ] **2.2** Sign In with Apple (required by App Store) via Supabase Auth
- [ ] **2.3** Auth state manager (logged in / logged out routing)
- [ ] **2.4** Camera positioning guide — 3 static screens showing side-on, deck-level, mid-pool angles
- [ ] **2.5** Pool calibration screen — 3-option picker: 25 meters, 25 yards, 50 meters
- [ ] **2.6** Save pool preference to Supabase `profiles` table
- [ ] **2.7** Skip onboarding on subsequent launches (persist completion flag in SwiftData)

---

## Phase 3 — Video Import & Preprocessing

- [ ] **3.1** PHPickerViewController integration — import from camera roll
- [ ] **3.2** Validate video duration: reject if under 20s or over 5 minutes with clear error message
- [ ] **3.3** Compress video to 1080p using AVAssetExportSession if source is larger
- [ ] **3.4** Support both portrait and landscape orientations
- [ ] **3.5** Pool calibration confirmation on upload screen (show current setting, allow change)
- [ ] **3.6** Processing progress indicator — show estimated time, never blank screen
- [ ] **3.7** Upload compressed video + generated thumbnail to Supabase Storage
- [ ] **3.8** Delete local temp files after upload completes
- [ ] **3.9** Error state: if upload fails, show retry option with specific failure reason

---

## Phase 4 — Vision Framework: Metric Extraction

This is the core technical challenge of the app. Run entirely on-device.

- [ ] **4.1** Frame extraction pipeline — pull frames at configurable fps (target: 10fps) using AVAssetImageGenerator
- [ ] **4.2** VNDetectHumanBodyPoseRequest — run per frame, collect joint coordinates over time
- [ ] **4.3** No-swimmer detection — if Vision returns no joints for >80% of frames, surface "poor angle" error state
- [ ] **4.4** **Stroke count** — detect arm-entry events (wrist joint crossing waterline threshold); count per length
- [ ] **4.5** **Stroke rate** — derive from stroke count ÷ elapsed time per length (strokes/min)
- [ ] **4.6** **Split time** — detect wall-turn via direction reversal of swimmer position centroid; timestamp each length boundary
- [ ] **4.7** **Distance per stroke** — calculated: pool length ÷ stroke count per length
- [ ] **4.8** **Drop-off** — calculated: difference between first-length split and subsequent splits
- [ ] **4.9** **15m time** — virtual 15m line (calibrated from pool length + camera angle); detect when head crosses it
- [ ] **4.10** **Breakout distance** — detect first head-above-water event after each wall turn
- [ ] **4.11** Confidence scoring — assign High/Medium/Low per metric based on detection stability
- [ ] **4.12** Flag metrics as "unavailable" when confidence is too low — never show bad data
- [ ] **4.13** Serialize all metric output to structured JSON for storage and AI pipeline

**Metric JSON shape (reference):**
```json
{
  "event_type": "100 Free",
  "pool_length": "25m",
  "lengths": [
    {
      "length_number": 1,
      "split_seconds": 14.2,
      "stroke_count": 18,
      "stroke_rate_spm": 52.1,
      "distance_per_stroke_m": 1.39
    }
  ],
  "summary": {
    "total_time_seconds": 58.4,
    "avg_stroke_rate_spm": 51.6,
    "avg_distance_per_stroke_m": 1.37,
    "drop_off_seconds": 1.8,
    "fifteen_m_time_seconds": 6.9,
    "fifteen_m_confidence": "medium",
    "breakout_distance_m": 4.2,
    "breakout_confidence": "medium"
  }
}
```

---

## Phase 5 — AI Feedback Pipeline

Three-step pipeline: rules engine → LLM → validation.

- [ ] **5.1** Benchmark thresholds config file — placeholder values for 50/100/200 Free (update when Christopher provides expert data)
- [ ] **5.2** Server-side rules engine — compare each metric against thresholds; tag each as `within_range`, `borderline`, or `needs_work`
- [ ] **5.3** Build structured prompt — inject flagged metrics JSON, benchmark context, tone instructions, 120-word limit
- [ ] **5.4** OpenAI GPT-4o mini API call — send prompt, receive feedback card text
- [ ] **5.5** Output validation — check word count ≤ 120, correct format; retry once with tighter prompt on failure
- [ ] **5.6** Fallback — if 2 retries fail, return a templated response based on the top `needs_work` metric
- [ ] **5.7** If fewer than 3 metrics detected, skip AI call and return "insufficient data" message
- [ ] **5.8** Save feedback card + flag for founder review to Supabase `analyses` table
- [ ] **5.9** Never include PII or raw video in AI API calls — metrics JSON only

**Placeholder benchmark thresholds (to be updated by Christopher):**
```
Stroke rate (50 Free):   < 0.70s target | 0.70–0.85s borderline | > 0.85s needs_work
Stroke rate (100 Free):  < 0.75s target | 0.75–0.90s borderline | > 0.90s needs_work
Stroke rate (200 Free):  < 0.80s target | 0.80–0.95s borderline | > 0.95s needs_work
Distance per stroke:     > 1.5m target  | 1.3–1.5m borderline   | < 1.3m needs_work
Drop-off (100 Free):     < 1.0s target  | 1.0–2.0s borderline   | > 2.0s needs_work
15m time (50 Free):      < 6.5s target  | 6.5–7.5s borderline   | > 7.5s needs_work
Breakout distance:       > 5.0m target  | 4.0–5.0m borderline   | < 4.0m needs_work
```

---

## Phase 6 — Results Screen

- [ ] **6.1** Summary metric cards — one card per metric, showing value + confidence badge (High/Medium/Low)
- [ ] **6.2** Unavailable metrics shown with "–" and a tooltip explaining why
- [ ] **6.3** Split bar chart — one bar per length, showing split time; highlight fastest/slowest
- [ ] **6.4** AI feedback card — displayed below metrics with founder attribution styling
- [ ] **6.5** Video playback — AVPlayer with 0.25x, 0.5x, 1x speed controls
- [ ] **6.6** Frame-by-frame scrub slider below video
- [ ] **6.7** Save analysis to history (persist to Supabase + local SwiftData cache)
- [ ] **6.8** Export shareable image card — annotated still frame + top 3 metrics as PNG
- [ ] **6.9** Native iOS share sheet for the exported image card

---

## Phase 7 — Video Library / History

- [ ] **7.1** Fetch all analyses from Supabase, display most recent first
- [ ] **7.2** Each row: thumbnail, date, event type, top-line metric (e.g. "58.4s · 51.6 spm")
- [ ] **7.3** Tap row → opens full results screen for that analysis
- [ ] **7.4** Delete analysis — confirmation alert, then delete from Supabase + SwiftData
- [ ] **7.5** Empty state — prompt to upload first video if library is empty
- [ ] **7.6** Offline support — cached analyses readable with no network via SwiftData

---

## Phase 8 — Paywall & Subscriptions

- [ ] **8.1** StoreKit 2 product setup — configure $12/month and $89/year products in App Store Connect
- [ ] **8.2** 7-day free trial configured in App Store Connect (no credit card required)
- [ ] **8.3** Free tier enforcement — track `analyses_this_month` in Supabase; gate at 3
- [ ] **8.4** Gate AI feedback card behind Pro (free tier sees metrics only)
- [ ] **8.5** Gate export/share behind Pro
- [ ] **8.6** Paywall screen — value proposition, pricing, "Start Free Trial" CTA
- [ ] **8.7** Show paywall after 3rd free analysis attempt
- [ ] **8.8** StoreKit 2 purchase flow — handle success, cancellation, and error states
- [ ] **8.9** Restore purchases button (App Store requirement)
- [ ] **8.10** Subscription management — deep link to iOS Settings > [App] > Subscriptions
- [ ] **8.11** Update `profiles.subscription_status` in Supabase on purchase/restore/expiry

---

## Phase 9 — Account & Settings

- [ ] **9.1** Profile screen: display name, email, subscription status badge
- [ ] **9.2** Pool length preference — picker (25m / 25yd / 50m), synced to Supabase
- [ ] **9.3** Sign out
- [ ] **9.4** Delete account — confirmation dialog, delete all data from Supabase, sign out (GDPR/CCPA)
- [ ] **9.5** Privacy policy link (opens Safari)
- [ ] **9.6** Terms of service link (opens Safari)

---

## Phase 10 — App Store Prep & Submission

- [ ] **10.1** `PrivacyInfo.xcprivacy` manifest — declare all API use (Vision, Camera Roll, AVFoundation)
- [ ] **10.2** NSPhotoLibraryUsageDescription and NSCameraUsageDescription in Info.plist
- [ ] **10.3** App Store description written — no health/medical claims, position as "performance analysis"
- [ ] **10.4** App Store screenshots — 6.7" (iPhone 16 Pro Max), 6.1" (iPhone 15)
- [ ] **10.5** App icon — final design, all required sizes
- [ ] **10.6** Privacy policy published at a public URL (required before submission)
- [ ] **10.7** Terms of service published at a public URL
- [ ] **10.8** Performance test on iPhone 13: 2-minute video must process in < 45 seconds
- [ ] **10.9** TestFlight internal build — test full flow on physical devices
- [ ] **10.10** App Store Connect submission — allow 2-week buffer for review

---

## Deferred (Post-MVP)

These are explicitly out of scope until MVP ships and unlocked deliberately:

- In-app video recording (AVCaptureSession)
- Social share sheet (R-08)
- Video library filters (L-05)
- Notification preferences (A-02)
- RevenueCat SDK (replace StoreKit 2 direct if subscription complexity grows)
- V2: pose skeleton overlay, side-by-side comparison, progress dashboard
- V3: coach tier, multi-athlete, audio coaching cues
- Other strokes (backstroke, breaststroke, butterfly)
- Other distances beyond 50/100/200 Free

---

## Build Order Summary

```
Phase 0 (setup) → Phase 1 (shell) → Phase 2 (auth) → Phase 3 (video import)
→ Phase 4 (Vision metrics) → Phase 5 (AI feedback) → Phase 6 (results screen)
→ Phase 7 (library) → Phase 8 (paywall) → Phase 9 (settings) → Phase 10 (submission)
```

Phase 4 is the highest-risk phase — allocate the most time here and test on real pool footage early.
