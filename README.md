# NoorQuest (نور كويست)

Bilingual Islamic knowledge quiz game built with Flutter (Android-first, RTL/LTR ready).

- **English:** 8 stages of 20-question pools (320 total bilingual questions), 20-second per-question timers, ≥15/20 pass threshold, automatic pool rotation on failure, persistent progress, and full Arabic/English localization.
- **العربية:** لعبة مسابقات معرفية إسلامية ثنائية اللغة (8 مراحل × 20 سؤالاً مع تدوير المجموعات عند الإخفاق، مؤقت 20 ثانية، حد نجاح 15/20، وحفظ دائم للتقدم).

## Screenshots
> Add screenshots under `assets/images/screenshots/` before release.

## Features
- Full RTL/LTR mirroring (`Cairo` for Arabic, `Inter` for English).
- Pool rotation (`pool1` ↔ `pool2`) per category when a stage is failed.
- Timeout tracked separately as unanswered (not wrong).
- Five-tier final evaluation (`Excellent` / `ممتاز` down to `Weak` / `ضعيف`).
- Graceful audio fallback when MP3 files are missing.

## Audio Assets Setup
Place these 5 files in `assets/sounds/`:
- `correct.mp3`
- `wrong.mp3`
- `timeout.mp3`
- `stage_pass.mp3`
- `stage_fail.mp3`

Obtain CC0 or royalty-free clips from **SFXMint (CC0)** or **Pixabay**, then re-run `flutter pub get`.

## Build & Test (Android)
```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
