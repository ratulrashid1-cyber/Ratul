# QUITLY 2.0 — Product & Engineering Plan

**Product promise:** Quit Smoking. Take Back Your Life.  
**Audience:** Android users in Bangladesh first; Bangla and English from day one.  
**Approach:** Preserve the existing MVP on `main`; build 2.0 on `quitly-2.0-rebuild`.

## Product principles
- Calm, premium dark UI; accessible contrast, readable type, motion used sparingly.
- Recovery support without shame: a lapse is data, not failure.
- Offline-first personal tracking; sync and community require explicit sign-in and consent.
- Privacy by default. No contact scraping, public health data, or hidden sharing.
- Health estimates are educational approximations, not medical diagnoses or guarantees.

## 2.0 feature scope

### A. Onboarding & personal quit profile
- Language, timezone, quit date / planned quit date, cigarettes per day, pack size and price.
- Smoking pattern, reasons for quitting, high-risk moments and preferred coping strategies.
- Edit all baseline values; explain how edits affect estimates.

### B. Home dashboard & quit journey
- Smoke-free duration, cigarettes avoided, money saved, and progress cards.
- Daily check-in, streak calendar, milestones and recovery timeline.
- Clear empty states and a compassionate lapse / restart flow.

### C. Tracker & insights
- Add, edit, delete cigarette events with timestamp, count, trigger, mood and note.
- Daily / weekly / monthly views, trends, trigger breakdown and export.
- Distinguish unlogged days from zero-cigarette days; never infer zero from missing logs.

### D. Craving SOS & quit coach
- Configurable urge timer, paced breathing, grounding, water / movement prompts.
- Trigger-specific coping cards, quick check-in and post-craving reflection.
- Rule-based coach works offline; optional AI coach only after secure backend, consent and safety review.
- Emergency and medical guidance must be carefully bounded; never diagnose.

### E. Challenges & motivation
- 1, 3, 7, 14, 21, 30, 60, 90-day milestones and user-defined goals.
- Daily encouragement, badges and relapse-sensitive progress.

### F. QUITLY community
- Account, unique QUITLY ID, QR / invite link, friend requests, groups, challenges and leaderboard.
- Backend-enforced authorization, block/report, moderation, rate limits and privacy controls.
- No contacts permission by default; invite by share sheet or QR.
- Do not ship simulated online functionality as if it were live.

### G. Profile, settings & About
- Profile, language, notification preferences, privacy, data export / delete.
- Backup / restore and sync status.
- About > QUITLY Origins > Founding Circle: Ratul, Rafi and Ayan; place their group photo discreetly here after the user supplies the original image in this project workspace.

## Engineering architecture
- Flutter app with feature-first modules: onboarding, dashboard, tracker, craving, coach, challenges, community, profile, settings.
- Local persistence and migrations; repository interfaces separate UI from storage.
- Offline core must remain usable without account or network.
- Backend adapter for authentication, profile sync and community; secrets only in server-side environment, never committed to the app.
- Typed models, validation, error/loading/empty states, accessibility and localization.
- Automated unit/widget tests for calculations, persistence, timer lifecycle, and lapse handling.

## Delivery gates
1. **Foundation:** complete Flutter project, reproducible Android build, lint and CI.
2. **Personal core:** onboarding, dashboard, tracker, SOS, journey, reports, local persistence.
3. **Coach & motivation:** trigger insights, coping library, milestones, notifications.
4. **Online platform:** backend schema, auth, sync, friend/community flows, moderation and security review.
5. **Release readiness:** tests on real Android devices, backup/restore, privacy disclosures, signed release build and installation/upgrade checks.

## Current verified repository state
- The repository currently contains `lib/main.dart`, `README.md`, one APK workflow and a starter ZIP.
- It does not currently contain a root `pubspec.yaml` or committed Android platform folder.
- Existing screens are an early local MVP; friend search, live groups and AI are not implemented.
- Therefore, a successful workflow artifact is not evidence that all 2.0 features are complete.

## Release acceptance criteria
- Fresh install and upgrade both work without losing existing user data.
- No crash on empty data, invalid input, app backgrounding or timer cancellation.
- All personal features function offline.
- Estimates update predictably when baseline settings change.
- Bangla and English strings are complete for shipped screens.
- Online features are hidden or clearly marked unavailable until backend tests pass.
- Privacy and safety review completed before public rollout.
