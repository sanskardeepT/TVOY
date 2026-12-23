# TVOY Audit

| Check | How it was run | Result |
|---|---|---|
| Workspace files | Inspected the workspace root | No project files were present initially |
| Local Git checkout | `git init --initial-branch=main`, configured `origin`, then `git status --short --branch` | Initialized on `main`; `origin` points to the requested GitHub repository |
| GitHub repository | GitHub public API metadata and `git ls-remote --heads` | `sanskardeepT/TVOY` is public, default branch `main`, size 0, no branch refs |
| GitHub CLI authentication | `gh auth status` | Not logged in; push is blocked until owner authenticates |
| Flutter and Dart | `flutter --version; dart --version` | Command did not return within 150 seconds; stopped without version output |
| Node and npm | `node --version; npm --version` | Node `v24.19.0`; npm `11.17.0` |
| Firebase CLI | `firebase --version` | Command not found |
