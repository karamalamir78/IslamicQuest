# Noor Al-Islam (نور الإسلام)

A bilingual Arabic/English Islamic knowledge quiz app built with Flutter.

## Current implementation

- Arabic RTL and English LTR localization.
- Quiz engine with a 20-second question timer, answer feedback, scoring, and a stage pass threshold.
- Persistent progress and question-pool rotation after a failed stage.
- Android-first Flutter project with automated analysis, tests, and release APK workflow.

## Important content status

The game configuration currently defines eight subject stages and two question pools per subject. **Only the two Quran question-pool files are currently present in the repository.** The other fourteen pool files must be authored, checked against reliable Islamic references, and added before the remaining seven stages can be played. The configured stage count is not proof that all content is complete.

The repository also does not yet contain the referenced logo image or the five optional sound files. The interface has a fallback for the missing logo; optional audio assets are not bundled yet.

Religious questions and explanations should be reviewed by a qualified subject-matter reviewer before public release. Verify hadith grading and disputed scholarly classifications rather than presenting weak or disputed reports as established facts.

## Build and test

Run `flutter pub get`, `flutter gen-l10n`, `flutter analyze`, `flutter test`, then `flutter build apk --release`.

The GitHub Actions workflow builds a release APK and uploads it as the `noor-al-islam-release-apk` artifact.
