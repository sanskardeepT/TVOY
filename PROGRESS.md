# TVOY Progress

## Done
- Confirmed the linked GitHub repository is public and currently empty.
- Initialized the local Git repository on `main` and configured the requested `origin`.
- Added this progress file and the initial audit log.

## Doing
- Phase 0: repository, development/production Firebase, CI, and local debug setup.

## Blocked
- GitHub CLI is not authenticated, so pushing is not available yet.
- Firebase projects, billing setup, and Android device testing require owner access.
- Firebase CLI is not installed.
- Flutter is installed, but `flutter --version` did not return within 150 seconds.

## Decisions
- Group changes into small, coherent commits and push after each few updates/milestones, once GitHub authentication is available.
- Do not store passwords, tokens, or private keys in the repository or chat.
- The GitHub origin is `https://github.com/sanskardeepT/TVOY.git`.

## Next step
- Resolve Flutter startup, authenticate GitHub, and collect Firebase/device details; then continue Phase 0 scaffolding.
