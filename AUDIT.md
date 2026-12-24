# TVOY Audit

| Check | How it was run | Result |
|---|---|---|
| Workspace files | Inspected the workspace root | No project files were present initially |
| Local Git checkout | `git init --initial-branch=main`, configured `origin`, then `git status --short --branch` | Initialized on `main`; `origin` points to the requested GitHub repository |
| GitHub repository | GitHub public API metadata and `git ls-remote --heads` | `sanskardeepT/TVOY` is public, default branch `main`, size 0, no branch refs |
| GitHub authentication | `gh auth status`, followed by direct `git push` | GitHub CLI is not logged in, but push succeeded through the configured Git credential helper |
| Flutter and Dart | `flutter --version; dart --version` | Command did not return within 150 seconds; stopped without version output |
| Node and npm | `node --version; npm --version` | Node `v24.19.0`; npm `11.17.0` |
| Firebase CLI | `firebase --version` | Command not found |
| Dart SDK | `C:\Users\Sanskardeep\flutter\bin\cache\dart-sdk\bin\dart.exe --version` | Dart `3.12.1` stable |
| Flutter SDK | `flutter.bat --version --machine` with CI mode | Flutter `3.44.1` stable |
| Firebase CLI | `firebase --version` after global npm install | Firebase CLI `16.0.1` |
| Public product reference | Opened the public Google Play listing and YouTube channel | Listing describes anonymous letters to strangers, friendship/romance, harmful-message screening, and reporting. The channel page exposed no walkthrough; no in-app flow inferred. |
| Reference content boundary | Reviewed the supplied build prompt and public listing | XAPK not decompiled or inspected; no Letterfly code, assets, or exact UI reproduced. TVOY follows its own supplied moth/lantern visual direction. |
| Android Flutter scaffold | `flutter create --platforms=android --project-name=tvoy --org=com.example --empty .` | Generated successfully; dependencies resolved |
| Dart format | `dart format lib`, then `dart format --output=none --set-exit-if-changed lib` | One generated file formatted; subsequent check passed with no changes |
| Flutter analysis | `flutter analyze` | No issues found |
| Android debug APK | `flutter build apk --debug` | Failed: Windows Application Control blocked Flutter's `impellerc.exe` shader compiler; no policy bypass attempted |
| Connected devices | `flutter devices` | Windows, Chrome, and Edge detected; no Android device or emulator |
| XAPK exclusion | `git check-ignore Letterfly_1.2.xapk` | Archive is ignored by Git and was not opened or modified |
| CI workflow | Added `.github/workflows/flutter.yml` using `actions/checkout@v6`, `subosito/flutter-action@v2`, and Flutter `3.44.1`; checked run 51506056639 in the public GitHub Actions API | Passed: formatting, analysis, and Android debug APK build |
