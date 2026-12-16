# RoadShelf: native Android Automotive variant

RoadShelf is an unofficial automotive adaptation of [Absorb](https://github.com/pounat/absorb), based on upstream revision `2356e39520e810be6fde2b838cb49e29e8d6ca5c`. The original authors retain their copyrights. This fork remains licensed under GPL-3.0; see LICENSE. The source for the exact distributed version and build instructions must accompany any binary release.

This variant is for built-in Android Automotive OS, including the requested Silverado EV. It is separate from upstream's Android Auto phone projection. Package: `io.github.lucasmcoleman.absorbautomotive`; display name: RoadShelf.

## Intended behavior

- Android Automotive owns the driving media interface and uses the existing media browser and playback service.
- The app exposes a parked setup activity for Audiobookshelf server sign-in and sign-out. It does not expose the phone library/ebook UI as an automotive launcher.
- A signed-out media host receives an authentication error with a parked sign-in action. Account credentials are never sent over the native authentication-state channel.
- Cast, Wear, home-screen widgets and in-app APK updating are excluded from this variant.
- New downloads and automatic prefetch are disabled in this streaming variant. Existing completed local media records are retained; migration of previously queued transfers requires separate verification.
- Server setup supports username/password login. Browser-based SSO is hidden in this automotive build; an SSO-only server cannot be configured through this setup screen.
- Media initialization starts independently of the first screen. If initialization fails, parked setup presents a Retry action.

## Build

The signed release verification uses Flutter 3.47.0 (Dart 3.13.0), Gradle 8.14, AGP 8.11.1 and isolated Java 17. An earlier debug attempt used Android Studio JBR 21; Java/Kotlin bytecode targets remain 17. Install Android SDK platform 36, Build Tools 35.0.0 and 36.0.0, NDK 28.2.13676358 and CMake 3.22.1. Keep dependency caches and build output on a disk with sufficient space.

```text
flutter pub get
flutter test --dart-define=AUTOMOTIVE_BUILD=true test/automotive_auth_test.dart
flutter test --dart-define=AUTOMOTIVE_BUILD=true test/automotive_streaming_only_test.dart
flutter build apk --debug --flavor automotive --dart-define=AUTOMOTIVE_BUILD=true --dart-define=PLAYSTORE_BUILD=true
flutter build appbundle --release --flavor automotive --dart-define=AUTOMOTIVE_BUILD=true --dart-define=PLAYSTORE_BUILD=true
```

Release signing reads android/automotive/key.properties (storeFile, storePassword, keyAlias and keyPassword) and uses a dedicated upload keystore; never add keys, passwords, account tokens or server credentials to this repository. Debug signing is not a Play release signature.

## Acceptance and distribution

The automotive manifest explicitly disables Impeller for the pinned Flutter version. In the Windows headless Android 14 Automotive emulator, RoadShelf's parked screen repeatedly crashed the host renderer with Impeller enabled. The otherwise identical signed APK with Impeller disabled rendered setup and passed the signed-out media and driving-restriction sequence. Minimal static Flutter controls passed in both modes, so the precise failing UI or graphics operation remains unidentified. This is a tested compatibility workaround in that environment, not proof of a truck hardware defect. Flutter logs that opt-out is deprecated: keep the toolchain pinned and repeat real-screen and playback acceptance before upgrading Flutter or removing this setting.

Build success alone is insufficient. Check the merged manifest and test cold media-service startup, signed-out sign-in action, parked login, browse/play/pause/seek, reconnect after process death and sign-out. Test through an AAOS media host, then through the actual truck. Use Google Play's Android Automotive OS media form-factor track, not the phone track. Store availability and actual truck playback require separate observed evidence.

This file describes the intended implementation, not a claim that build, review, publishing or vehicle acceptance has completed. Refer to the release evidence for the tested version and remaining limits.
