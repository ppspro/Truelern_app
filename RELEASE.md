# Release configuration

The production app identifier is `com.truelern.app` and the current release is `1.0.1 (2)`.

## iOS IPA

The GitHub Actions workflow at `.github/workflows/ios-release.yml` runs on a macOS runner for manual dispatches and `v*` tags. It intentionally fails before building if App Store signing secrets are missing. Configure these repository secrets:

- `IOS_CERTIFICATE_BASE64`: base64 of the Apple Distribution `.p12` certificate
- `IOS_CERTIFICATE_PASSWORD`: password for that `.p12`
- `IOS_PROVISIONING_PROFILE_BASE64`: base64 of the App Store provisioning profile for `com.truelern.app`
- `IOS_PROVISIONING_PROFILE_NAME`: exact profile name
- `IOS_TEAM_ID`: Apple Developer Team ID
- `IOS_GOOGLE_CLIENT_ID`: iOS OAuth client ID for the registered `com.truelern.app` bundle
- `KEYCHAIN_PASSWORD`: optional temporary keychain password

The workflow injects the iOS Google client ID and reversed URL scheme from `IOS_GOOGLE_CLIENT_ID`. The Android SHA-1 fingerprint is not an iOS signing credential and cannot replace that iOS client configuration.

## Android release

Copy `android/key.properties.example` to `android/key.properties` for local release builds. CI must provide a real release keystore and generate that file before running `flutter build appbundle --release -Pci=true`; the Gradle build rejects CI release builds without it. Never commit `key.properties`, keystores, certificates, passwords, or test account credentials.
