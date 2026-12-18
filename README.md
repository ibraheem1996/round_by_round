# Round by Round

A Flutter workout tracker for Android and iOS with Arabic and English interfaces. The current app includes onboarding, sign-in, initial body-weight setup, the bundled exercise library, custom exercises, and routine management with ordered exercises. Training changes are saved in Drift and synced through Firestore.

## Local development

Flutter is pinned in [`.fvmrc`](.fvmrc). Run the checks from the project root.

```sh
fvm flutter pub get
fvm dart format --output=none --set-exit-if-changed lib test
fvm flutter analyze
fvm flutter test
```

Regenerate Drift, Freezed, and Injectable outputs with `fvm dart run build_runner build`. Regenerate localization after editing the ARB files with `fvm flutter gen-l10n`.

## Firestore rules tests

With Firebase CLI, Java, and Node.js installed, run the rules tests against a local demo project. This uses the repository rules and a temporary Emulator configuration.

```sh
rules_test_dir=$(mktemp -d)
cp firestore.rules "$rules_test_dir/firestore.rules"
cat > "$rules_test_dir/firebase.json" <<'JSON'
{"firestore":{"rules":"firestore.rules"},"emulators":{"auth":{"port":19099},"firestore":{"port":18780},"ui":{"enabled":false}}}
JSON
firebase --config "$rules_test_dir/firebase.json" emulators:exec \
  --project demo-round-by-round-routines --only auth,firestore \
  'node --test test/firestore/routines.rules.test.mjs'
```

## CI and internal Android distribution

Flutter CI checks formatting, analysis, and tests on pull requests and pushes to `main`, and on manual runs. After checks pass on an internal pull request or a manual run, the workflow verifies the signed Release APK and distributes it to `internal-testers` in Firebase App Distribution. The signing keystore and Firebase service account come from GitHub Secrets. Firestore rules deployment is separate. [Flutter CI workflow](.github/workflows/flutter-ci.yml)
