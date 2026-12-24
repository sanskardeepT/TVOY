# TVOY Progress

## Done
- Confirmed the linked GitHub repository is public and currently empty.
- Initialized the local Git repository on `main` and configured the requested `origin`.
- Verified Flutter 3.44.1, Dart 3.12.1, Node 24.19.0, npm 11.17.0, and installed Firebase CLI 16.0.1.
- Selected temporary Android application ID `com.example.tvoy`.
- Generated the Android Flutter scaffold and added GitHub Actions CI for formatting, analysis, and a debug APK build.
- `dart format` and `flutter analyze` pass.
- GitHub Actions run 51506056639 passed, including the Android debug APK build on its hosted runner.
- Added an ignore rule for `.xapk` files; the supplied archive remains local and unmodified.
- Reviewed all six public Letterfly Play Store screenshots for broad visual and interaction patterns only; no code, assets, or exact screens were copied.

## Doing
- Phase 1: original TVOY visual direction and screen prototypes. The home direction now uses a deep woodland palette, an original painted forest scene, the moth-and-lantern mark, and one primary action. Screen approval is pending.
- Retest after the latest home redesign: `dart format lib test`, `flutter analyze`, and `flutter test` all pass; three widget tests passed.

## Blocked
- Firebase projects, billing setup, and Android device testing require owner access.
- Development/production Firebase projects and Firestore region are undecided.
- Google/Firebase sign-in and Blaze billing readiness are unconfirmed.
- No Android test phone is currently available.
- Local debug APK build is blocked by Windows Application Control denying Flutter's `impellerc.exe`; no bypass attempted.

## Decisions
- Group changes into small, coherent commits and push after each few updates/milestones; Git pushes work through the configured credential helper.
- Do not store passwords, tokens, or private keys in the repository or chat.
- The GitHub origin is `https://github.com/sanskardeepT/TVOY.git`.
- Use the public Letterfly listing only as high-level product context; do not decompile its XAPK or copy its code, screens, or assets. Follow TVOY's original moth/lantern art direction.
- Defer Phase 0 owner-dependent Firebase and device setup; continue with Phase 1 while keeping those prerequisites visible.

## Next step
- Review the redesigned Phase 1 preview and refine it from owner feedback. Return to Phase 0 Firebase and device acceptance after the owner-dependent setup is available.
