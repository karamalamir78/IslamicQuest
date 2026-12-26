# Noor Al-Islam (نور الإسلام)

A bilingual Arabic/English Islamic knowledge quiz app built with Flutter.

## Current implementation

- Arabic RTL and English LTR localization.
- Quiz engine with a 20-second question timer, answer feedback, scoring, and a stage pass threshold.
- Persistent progress and question-pool rotation after a failed stage.
- Android-first Flutter project with automated analysis, tests, and release APK workflow.

## Important content status

The game configuration currently defines eight subject stages and two question pools per subject. **Only the two Quran question-pool files are currently present in the repository.** The other fourteen pool files must be authored, checked against reliable Islamic references, and added before the remaining seven stages can be played. The configured stage count is not proof that all content is complete.

The repository still does not contain the referenced logo image. Seven non-musical, natural-source sound effects from Halal Sound Effects are bundled locally for offline playback: tap, select, success, error, timer_end, goal_reached and warning. The existing sound-effects setting controls playback.

Religious questions and explanations should be reviewed by a qualified subject-matter reviewer before public release. Verify hadith grading and disputed scholarly classifications rather than presenting weak or disputed reports as established facts.

## Build and test

Run `flutter pub get`, `flutter gen-l10n`, `flutter analyze`, `flutter test`, then `flutter build apk --release`.

The GitHub Actions workflow builds a release APK and uploads it as the `noor-al-islam-release-apk` artifact.


## Sound effects

The app bundles seven natural, non-musical effects from [abdulmominsakib/halal-sound-effects](https://github.com/abdulmominsakib/halal-sound-effects). Files are stored in `assets/sounds/` and packaged with the APK, so no network access is needed for playback. The in-app Sound effects setting enables or disables them. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for the MIT license notice.

### Sound mapping

- Button feedback: `tap`
- Answer selection: `select`
- Correct answer: `success`
- Incorrect answer: `error`
- Question timer expiry: `timer_end`
- Stage passed: `goal_reached`
- Stage failed: `warning`
