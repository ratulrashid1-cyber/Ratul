# QUITLY

**Quit Smoking. Take Back Your Life.**

QUITLY is a Bangladesh-focused smoking-cessation companion app, built with Flutter.

## QUITLY 2.0
The 2.0 rebuild is being developed on the `quitly-2.0-rebuild` branch. See [the product and engineering plan](docs/QUITLY_2_0_PLAN.md).

Planned modules:
- Personal quit profile and bilingual onboarding
- Quit journey dashboard, milestones and recovery timeline
- Detailed cigarette tracker and trend reports
- Craving SOS and offline coping coach
- Challenges, motivation and notifications
- QUITLY ID, friends, groups and community (requires a secured online backend)
- Profile, privacy, export/backup and About > QUITLY Origins

## Development
The repository keeps the original MVP on `main`. The 2.0 branch introduces a root Flutter package manifest and generates Android platform files in CI.

### Local build
1. Install Flutter stable and Android SDK.
2. Run `flutter create --platforms=android --org com.ratul.quitlynext --project-name quitly .` once to generate Android platform files.
3. Run `flutter pub get`.
4. Run `dart format lib test`, `flutter analyze`, and `flutter test`.
5. Build with `flutter build apk --release`.

GitHub Actions builds the Android APK and uploads it as the `QUITLY-Android-APK` artifact.

## Privacy and safety
Personal quit logs should remain private by default. Live accounts, sync, friends and AI features must not be represented as working until the backend, authorization, consent, privacy and safety checks are implemented. Health progress estimates are educational approximations, not medical guarantees.
