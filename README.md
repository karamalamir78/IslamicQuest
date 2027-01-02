# Noor Al-Islam (نور الإسلام)

A Flutter Islamic knowledge quiz with Arabic RTL and English LTR interface support.

## Current implementation

- Arabic RTL and English LTR localization.
- 24 configured stages, each selecting 20 questions from the shared Islamic general-knowledge bank.
- The bundled question bank contains 495 structurally valid, deduplicated questions from the supplied source file.
- 20-second question timer, answer feedback, scoring, and a 15/20 stage pass threshold.
- Persistent progress and stage retry/rotation handling.
- Seven bundled non-musical sound effects for offline UI/gameplay feedback.
- Three recorded Arabic narration clips streamed from an external CDN; these clips require an internet connection. If playback fails, the app attempts Arabic female text-to-speech only when the device exposes a voice explicitly marked as female.
- Android CI builds a release APK, an App Bundle, and a debug APK for device testing.

## Content quality and limitations

The 24 stages currently use one shared general-knowledge question bank, divided into 20-question stage slices. They are not 24 independently authored subject-specific pools. The source bank contains 495 valid questions after exact normalized-question deduplication; 15 valid questions remain outside the 24 stage slices.

Question structure was checked programmatically, but this does not constitute scholarly verification of every answer, explanation, hadith attribution, or religious classification. A qualified reviewer should verify religious content before public release.

English question and answer translations are not yet populated in the supplied bank; the interface may fall back to Arabic text in English mode.

The repository does not yet contain the referenced app logo. Confirm all required image assets before public release.

## Build and test

Use Flutter 3.24.0 and Java 17 in CI.

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --debug --target-platform android-arm64
flutter build apk --release --target-platform android-arm64
flutter build appbundle --release --target-platform android-arm64
```

The GitHub Actions workflow uploads:
- `noor-al-islam-qa-debug-apk`: installable debug build for device testing.
- `noor-al-islam-android-apk-signed`: release APK when signing secrets are configured; otherwise `noor-al-islam-review-apk-unsigned`.
- `noor-al-islam-play-aab-signed`: signed App Bundle when signing secrets are configured; otherwise `noor-al-islam-review-aab-unsigned`.

## Android signing

Configure these GitHub Actions repository secrets for release signing:
- `ANDROID_UPLOAD_KEYSTORE_BASE64`
- `ANDROID_KEYSTORE_PASSWORD`
- `ANDROID_KEY_ALIAS`
- `ANDROID_KEY_PASSWORD`

Never commit the keystore or expose its passwords. Back up the keystore securely. Keep the same signing key for future updates unless using a supported Play App Signing key-upgrade process.

## Sound effects

Seven natural, non-musical effects from [abdulmominsakib/halal-sound-effects](https://github.com/abdulmominsakib/halal-sound-effects) are bundled under `assets/sounds/` for offline playback: tap, select, success, error, timer_end, goal_reached and warning. The in-app sound setting controls playback. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for the MIT license notice.
