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
- Replaced the debug-oriented start with a cinematic forest/firefly splash and a first-run welcome path.
- Added an adult self-confirmation and preview-rules gate; it is not age verification or a legal consent service.
- Added optional same-age-group/any-adult-age and same-gender/any-gender preferences. No preference is automatically widened.
- Added a clearly disclosed automated practice exchange, sample inbox letters with one named firefly per unopened letter, and sample letter-arrival flow.
- Added local previews for the five-free-letter limit, optional rewarded-ad credit, account actions, policies, safety, and Plus. These are not connected to production services.
- Added local contact-detail warnings in composition; they are best-effort and are not comprehensive moderation.
- `dart format lib test`, `flutter analyze`, and `flutter test` pass; all 10 widget tests pass.
- Browser-smoke-tested the complete first-run and sample-letter flow; recorded `tvoy-first-run-demo.webm` and its Playwright script in the session folder.

## Doing
- Waiting for owner review of the current prototype. The first-run and sample-letter flow is validated, but the product screens and visual direction are not yet owner-approved.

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
- Get owner feedback on this first-run prototype. Before release, replace the local previews with backend-backed matching, messaging, moderation, account deletion, subscriptions, ads, and age assurance; complete legal/privacy review, Play Console disclosures, and device testing. Do not present sample users or messages as real.
