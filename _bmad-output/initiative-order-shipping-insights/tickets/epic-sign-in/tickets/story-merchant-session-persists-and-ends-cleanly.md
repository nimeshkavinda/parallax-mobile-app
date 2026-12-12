---
id: 3
type: story
title: "Merchant session persists and ends cleanly"
parent: epic-sign-in
covers: [E01-REQ-01, E01-REQ-03, E01-REQ-04]
okrs: [OKR-1]
invariants: [INV-4, INV-5]
context: [_bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md, _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md, _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/decisions/dr-5-anonymous-firebase-auth.md, _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/decisions/dr-6-config-and-secrets.md]
after: [2]
refined: true
hitl: true
risk: high
---

# Merchant session persists and ends cleanly

## Description

After mock login the app holds a Firebase anonymous identity and keeps the session as Remember me says; logout and any 401 end it cleanly. This is the first Firebase story: a person creates the Firebase project and the Firebase client config stays out of git.

## Requirements

- **INV-5 — Ignore first:** `.gitignore` shall list `lib/firebase_options.dart`, `android/app/google-services.json` and `ios/Runner/GoogleService-Info.plist` before `flutterfire configure` runs.
- **INV-5 — Wizard env:** `.gitignore` shall list `.wizard.local.env`.
- **INV-5 — Wizard script:** The repository shall track `scripts/wizard-accounts.sh` only after a secret scan of it reports no findings.
- **INV-5 — Example file:** The repository shall commit `lib/firebase_options.example.dart` with the generated file's shape and placeholder values.
- **INV-5 — Nothing leaks:** WHEN `flutterfire configure` finishes, `git status` shall list none of the three Firebase client config files.
- **AD-5 — Firebase init:** WHEN the app starts, `main.dart` shall initialize Firebase before the first frame.
- **E01-REQ-03 — Anonymous sign-in:** WHEN mock login succeeds, `SessionCubit` shall call `signInAnonymously` on Firebase Auth.
- **E01-REQ-03 — Anonymous failure:** IF anonymous sign-in fails, THEN `SessionCubit` shall log the failure and still open `/dashboard`.
- **E01-REQ-03 — Remember me on:** WHEN login succeeds with Remember me checked, `SessionRepository` shall store the token and merchant profile in `flutter_secure_storage`.
- **E01-REQ-03 — Remember me off:** WHEN login succeeds with Remember me unchecked, `SessionRepository` shall keep the token and merchant profile in memory only.
- **E01-REQ-01 — Restore:** WHEN the app launches with a stored session, the splash shall restore it and open `/dashboard`.
- **E01-REQ-01 — Restore Firebase:** WHEN the splash restores a stored session, `SessionCubit` shall call `signInAnonymously` again.
- **E01-REQ-01 — No session:** WHEN the app launches without a stored session, the splash shall open `/login`.
- **AD-12 — Local store:** One `LocalStore` shall own the `shared_preferences` keys for the notifications list and the cached dashboard.
- **E01-REQ-03 — Logout session:** WHEN the merchant taps Log out, `SessionCubit` shall delete the stored session.
- **E01-REQ-03 — Logout Firebase:** WHEN the merchant logs out, `SessionCubit` shall sign out of Firebase Auth.
- **E01-REQ-03 — Logout inbox:** WHEN the merchant logs out, `SessionCubit` shall clear the notifications list in `shared_preferences`.
- **E01-REQ-03 — Logout cache:** WHEN the merchant logs out, `SessionCubit` shall clear the cached dashboard in `shared_preferences`.
- **E01-REQ-04 — Expired session:** IF any mock request other than login returns 401, THEN a Dio interceptor shall call `SessionCubit.logout()`.
- **E01-REQ-04 — Expired copy:** WHEN logout follows an expired session, the login screen shall show "Your session ended. Sign in again."
- **E01-REQ-04 — Login excluded:** The 401 interceptor shall leave the login request's 401 to story 2's "Wrong email or password." handling.
- **OKR-1 — Tests:** `flutter test` shall pass with `bloc_test` cases for restore, Remember me on and off, logout clearing every key, anonymous failure and expired session.

## Invariants & Boundaries

- Binding invariants: `INV-4` (Failures), `INV-5` (Secrets)
- Must not change: story 2's login error copy and drawer.
- Out of this story: topic subscribe and unsubscribe (epic-status-push story 2 adds them to login, restore and logout).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| INV-5 | Run `flutterfire configure`, then `git status` | None of the three config files listed; example file tracked | CLI |
| Remember me on | Log in checked, kill and relaunch | Splash opens the dashboard | Emulator run |
| Remember me off | Log in unchecked, kill and relaunch | Splash opens Login | Emulator run |
| Anonymous sign-in | Log in | Firebase console Authentication lists an anonymous user | Firebase console |
| Anonymous failure | Fake Firebase Auth throws | Dashboard opens; failure logged | `bloc_test` |
| Logout | Seed both `shared_preferences` keys, tap Log out | Login opens; both keys and the stored session are gone | `bloc_test` |
| Expired session | Fake Dio adapter returns 401 on a non-login request | Login shows "Your session ended. Sign in again." | Interceptor and `bloc_test` |

Verify: With Remember me checked, an app restart goes straight to the dashboard; Log out returns to Login and a restart then shows Login; `git status` lists no Firebase client config.

## References

- parent — _bmad-output/initiative-order-shipping-insights/tickets/epic-sign-in/epic-sign-in.md, section Requirements
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#state-patterns
- design — _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md#component-patterns
- architecture — _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md (AD-5, AD-10, AD-12, section Structural seed and operations)
- architecture — _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/decisions/dr-5-anonymous-firebase-auth.md
- architecture — _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/decisions/dr-6-config-and-secrets.md

## Notes

- Builder step: run `flutterfire configure --project=<id>` on the story's feature branch, with `<id>` from `.wizard.local.env`.
- Decision: 2026-12-12, user chose. `scripts/wizard-accounts.sh` is committed after a secret scan, and `.wizard.local.env` moves from `.git/info/exclude` into `.gitignore`.
- The person steps: run `scripts/wizard-accounts.sh` (Firebase project on Blaze with a USD 1 budget alert, Anonymous Auth, Firestore, Storage and Cloud Messaging enabled), which writes the project ID to `.wizard.local.env`; then sign in to the Firebase CLI so the builder can run `flutterfire configure`.
- Decision: 2026-12-12, agreed with the user before slicing. Firebase client config files are gitignored before `flutterfire configure` runs, and `lib/firebase_options.example.dart` is committed (AD-10).
- Decision: 2026-12-12, agreed with the user before slicing. Logout also clears the notifications inbox and the cached dashboard in `shared_preferences`.
- Decision: 2026-12-12, agreed with the user before slicing. A Dio interceptor sends any 401 to `SessionCubit.logout()`, which shows "Your session ended. Sign in again."
- Decision: 2026-12-12, user chose. If anonymous Firebase sign-in fails after mock login, login still succeeds; Firebase-backed actions show their own errors later.
- High risk: beyond the criteria, run a secret scan of the branch before the PR and confirm it finds no Firebase API key.
- Skills: firebase-basics, flutter-setup-declarative-routing, dart-add-unit-test, dart-run-static-analysis. Run `dart-run-static-analysis` before the PR.
