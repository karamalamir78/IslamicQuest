# Google Play release preparation

This project uses Play App Signing. Google Play keeps the app-signing key; the project owner keeps a separate upload key.

## Required GitHub Actions secrets

A repository administrator or the adult release manager must add these under:
Settings -> Secrets and variables -> Actions -> New repository secret

- `ANDROID_UPLOAD_KEYSTORE_BASE64`: the upload keystore encoded as Base64.
- `ANDROID_KEYSTORE_PASSWORD`: the keystore password.
- `ANDROID_KEY_ALIAS`: the upload key alias.
- `ANDROID_KEY_PASSWORD`: the upload key password.

Never commit a keystore, passwords, private key material, or decoded keystore to this repository. Do not paste secrets into issues, pull requests, chat, or workflow logs. Keep a secure offline backup of the keystore and its passwords.

## Workflow behavior

- If all four secrets are configured, the workflow signs the Android App Bundle with the upload key.
- If they are absent, the workflow deliberately creates an unsigned review bundle and emits a warning. That artifact must not be uploaded to Play Console.
- The QA APK is unsigned and is not for distribution.
- The workflow also uploads the generated `pubspec.lock` so the resolved dependency versions can be reviewed and committed.

## Before the first Play upload

1. The adult release manager creates the app entry in Play Console and enrolls it in Play App Signing.
2. Generate a dedicated upload key and securely back it up.
3. Add the four secrets above to GitHub Actions.
4. Confirm the workflow reports that it used the configured upload key.
5. Verify the AAB signature before uploading it.
6. Complete Play Console's app-content, data-safety, target-audience, privacy-policy, and testing declarations accurately.
7. Have the Islamic question content reviewed by a qualified reviewer before public release.

Do not upload an unsigned bundle. Do not reuse the debug signing key for production.
