# RoadShelf 1.15.1 (317) release source

RoadShelf is an unofficial Android Automotive OS adaptation of Absorb. This source snapshot begins at Absorb revision `2356e39520e810be6fde2b838cb49e29e8d6ca5c` and includes the RoadShelf source changes, the streaming-only variant and the automotive-only `EnableImpeller=false` setting. Original copyright and license notices are included with the source. RoadShelf is distributed under GPL-3.0 as described in `LICENSE` and `AUTOMOTIVE.md`.

## Release identification

The application ID is `io.github.lucasmcoleman.absorbautomotive`, version name `1.15.1`, version code `317`. `release-provenance.json` records the SHA-256 of the accepted signed APK and its matching signed AAB. `SOURCE-FILES.sha256` lists the included files and their contents. The source snapshot contains the app’s buildable project files, vendored packages and build scripts. Public package registries and the listed native dependency source and binary repositories are used during a clean build.

## Build environment

- Flutter `3.47.0` stable, framework revision `4cf24164269a5ebf0c16a028a00727d0e77bbb05`, Dart `3.13.0`.
- Java 17, Gradle wrapper `8.14`, Android Gradle Plugin `8.11.1`, Kotlin `2.2.20`.
- Android SDK command-line tools, platforms `android-33` through `android-36`, Build Tools `35.0.0` and `36.0.0`, NDK `27.0.12077973` and `28.2.13676358`, CMake `3.22.1`. Some plugin modules use older compile SDKs or the AGP default NDK. The app itself compiles against Android 36 with NDK `28.2.13676358`.

Use `JAVA_HOME` for Java 17 and `ANDROID_HOME` for the Android SDK. If Flutter has a separate SDK or JDK configured, use `flutter config --android-sdk <sdk-path> --jdk-dir <jdk-path>` for the selected Flutter environment. Flutter generates `android/local.properties` from the local SDK paths. Install the toolchain packages and accept their licenses in your own SDK installation before building.

From the archive’s project root:

```text
flutter --version
flutter pub get --enforce-lockfile
flutter test --no-pub --dart-define=AUTOMOTIVE_BUILD=true test/automotive_auth_test.dart test/automotive_streaming_only_test.dart
flutter build apk --no-pub --release --flavor automotive --dart-define=AUTOMOTIVE_BUILD=true --dart-define=PLAYSTORE_BUILD=true
flutter build appbundle --no-pub --release --flavor automotive --dart-define=AUTOMOTIVE_BUILD=true --dart-define=PLAYSTORE_BUILD=true
```

Before the release build, create your own signing keystore and copy `android/automotive/key.properties.example` to `android/automotive/key.properties`. Replace the placeholders with your own local values. `storeFile` can be an absolute path or relative to the `android` directory. Use forward slashes or escaped backslashes in Windows property paths. The distributed binaries are signed with the RoadShelf Upload Key. A rebuild with your own key has a different signature. A byte-identical signed rebuild is not implied by these instructions.

The release APK is written to `build/app/outputs/flutter-apk/app-automotive-release.apk` and the bundle to `build/app/outputs/bundle/automotiveRelease/app-automotive-release.aab`. All three ABIs, `arm64-v8a`, `armeabi-v7a`, and `x86_64`, are included by the default target selection. To check a Gradle merged manifest with its symbolic resource names, run `pwsh -File android/check-automotive-manifest.ps1 -ManifestPath <merged-manifest.xml>`.

## Dependency sources and retained notices

- `pubspec.lock` pins hosted Dart libraries by version and registry checksum. The repository-local package overrides are included in `packages/`, including the modified `audio_service` and vendored Android Whisper and GGML code. Preserve their notices and the notices under `assets/foliate/`.
- Maven, Google Maven, Gradle Plugin Portal and Gradle Wrapper dependencies are resolved from the repositories and coordinates in the checked-in Gradle files. The three Android Gradle wrapper bootstrap files are included from the actual release worktree.
- The locked `pdfium_dart` `0.2.5` native asset hook downloads Android PDFium binaries from [pdfium-binaries release `chromium/7811`](https://github.com/bblanchon/pdfium-binaries/releases/tag/chromium%2F7811) (`pdfium-android-arm.tgz`, `pdfium-android-arm64.tgz`, and `pdfium-android-x64.tgz`). Its build recipes are in [pdfium-binaries](https://github.com/bblanchon/pdfium-binaries), with PDFium source on [the chromium/7811 branch](https://pdfium.googlesource.com/pdfium/+/refs/heads/chromium/7811/). The Dart package source and its hook come from the lockfile. The upstream PDFium download hook does not enforce per-binary hashes.
- Flutter engine sources for the pinned Flutter release are in the [Flutter 3.47.0 source tree](https://github.com/flutter/flutter/tree/3.47.0/engine/src/flutter). This archive does not embed the Flutter or Android SDK or dependency caches.

The archive omits local configuration, signing material and build outputs. The included signing example contains placeholders only.
