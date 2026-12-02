# SecondBrain client

SecondBrain client for Android and web.

## Toolchain

- FVM pins Flutter 3.50.1 in `.fvmrc` (latest stable release when scaffolded).
- The Dart package is `second_brain`; the Android application ID is `com.mehdii08.second_brain`.
- Only `android/` and `web/` platform projects were generated.

Run commands from this directory:

```sh
fvm flutter pub get
fvm flutter analyze
fvm flutter test
fvm flutter run -d chrome
```

Use `fvm flutter run` with an Android device or emulator selected to run on Android. The current client supports local areas and projects, including create/edit, move, reorder, area removal, and archive/restore. The other tabs are present as empty navigation surfaces for later milestones. Product behavior is specified in `../../docs/product-specification.md`; implementation status is in `../../docs/development-roadmap.md`.

## Web deployment

Pushes to `main` that change the client or its deployment workflow build and publish the web client with GitHub Actions. The site is served from `https://mehdii08.github.io/SecondBrain/`. The build uses the Flutter version in `.fvmrc` and sets `/SecondBrain/` as the web base path.
