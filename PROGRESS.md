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
- Added selectable age and gender preferences, optional sender-pool widening, and one animated, named firefly for each sample unopened letter. These are prototype interactions; matching and inbox data are not backed by a service.
- Installed the project-scoped Anti-Slop Design skill at `.agents/skills/anti-slop-design` from the reviewed `v4.1.0` tag and installed the Impeccable VS Code extension `4.2.2`. The current VS Code window may need a reload before using the extension.
- `dart format lib test`, `flutter analyze`, and `flutter test` pass; all seven widget tests pass.

## Doing
- Phase 1: original TVOY visual direction and screen prototypes. The home direction now uses a deep woodland palette, an atmospheric forest scene, a firefly mark, and one primary action. Screen approval is pending.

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
- Use public Letterfly materials only as high-level product context; do not decompile its XAPK or copy its code, screens, or assets. Follow TVOY's original firefly art direction.
- Defer Phase 0 owner-dependent Firebase and device setup; continue with Phase 1 while keeping those prerequisites visible.

## Next step
- Get owner feedback on the latest Phase 1 preview; build real persistence and recipient matching only after the required service and safety decisions are made. Return to Phase 0 Firebase and device acceptance after owner-dependent setup is available.
