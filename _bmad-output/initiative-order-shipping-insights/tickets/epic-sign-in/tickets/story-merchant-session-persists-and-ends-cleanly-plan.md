---
title: Merchant session persists and ends cleanly
type: feature
ticket: 3
created: '2026-12-12'
status: built
baseline_revision: '8e4783ab87b5589fc80e318db65fefcbdca5dc8f'
route: full
route_source: auto
risk: high
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context:
  - .claude/skills/firebase-basics/SKILL.md
  - .claude/skills/flutter-setup-declarative-routing/SKILL.md
  - .claude/skills/dart-add-unit-test/SKILL.md
  - .claude/skills/dart-run-static-analysis/SKILL.md
  - AGENTS.md
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/EXPERIENCE.md
  - _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md
  - _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md
  - _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/decisions/dr-5-anonymous-firebase-auth.md
  - _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/decisions/dr-6-config-and-secrets.md
---

<frozen-after-approval reason="Only the user can change approved intent">

## Intent

**Traces:** E01-REQ-01, E01-REQ-03, E01-REQ-04, INV-4, INV-5, OKR-1

Login currently loses the merchant's choice on restart. Restore remembered sessions securely, sign in to Firebase anonymously and clear merchant data on logout or expiry.

## Boundaries & Constraints

**Always:** INV-4 requires visible failure handling through failureMessage. INV-5 keeps keys and generated client files out of Git. Only the user installs global tools and creates cloud resources.

**Never:** Store passwords, log tokens, change the drawer or add topic subscriptions. Story 5.2 owns topics.

The user will create a dedicated Firebase project with the accounts wizard. Include only scripts/wizard-accounts.sh after a clean secret scan. Keep the Postman wizard local.

## I/O & Edge-Case Matrix

| ID | Scenario | Input | Expected behavior | Error handling |
|---|---|---|---|---|
| E01-REQ-03 | Login | Remember me checked | On success, SessionRepository shall save token and profile in secure storage. | Surface save failures. |
| E01-REQ-03 | Login | Unchecked | On success, the app shall keep the session in memory only. | Remove stale saved data. |
| E01-REQ-01 | Launch | Saved session | When restored, the app shall open Dashboard with the bearer active. | Reject malformed records. |
| E01-REQ-01 | Launch | No valid record | The splash shall open Login. | Report read errors. |
| E01-REQ-03 | Login or restore | Valid merchant | SessionCubit shall request anonymous Firebase sign-in on each success. | On failure, log safely and still open Dashboard. |
| E01-REQ-03 | Logout | Drawer action | The app shall clear bearer and secure session, sign out of Firebase and remove inbox and dashboard data. | Attempt all cleanup. Never report success while saved credentials remain. |
| E01-REQ-04 | Expiry | Non-login 401 | The interceptor shall trigger logout and Login shall show "Your session ended. Sign in again." | Ignore duplicate responses and responses from a previous session. |
| E01-REQ-04 | Login | Login 401 | Login shall show "Wrong email or password." | Skip expiry handling. |

If saving fails and no stale session can restore, continue in memory with a warning. On logout immediately remove access, record logout durably outside the secure session and retry failed deletion on launch. Offer retry and warn if cleanup is incomplete. Never rely on shared_preferences alone for a critical logout decision.

</frozen-after-approval>

## Code Map

- lib/app/app.dart owns the client, repositories, SessionCubit and router refresh listener. Keep one of each.
- lib/features/auth/view/splash_screen.dart already awaits startup. lib/app/router.dart redirects signed-in visits to Login.
- lib/features/auth/data/auth_repository.dart sets the bearer on login. Reuse AuthSession.fromJson and toJson for secure storage.
- test/helpers/fake_http_adapter.dart can simulate both 401 paths.

## Tasks & Acceptance

**Execution:**

- [x] Verify Gitleaks is available. Git excludes scripts locally. Scan scripts/wizard-accounts.sh directly with Gitleaks and include it only after a clean scan. Keep other scripts excluded.
- [x] Add /.wizard.local.env, /lib/firebase_options.dart, /android/app/google-services.json and /ios/Runner/GoogleService-Info.plist to .gitignore. Verify each before configuration.
- [x] Add firebase_core, firebase_auth, flutter_secure_storage and shared_preferences to pubspec.yaml at the spine ranges. After user setup, configure Android and iOS with FlutterFire. Provide lib/firebase_options.example.dart with placeholders.
- [x] Initialize Firebase in lib/main.dart before the first frame. Keep config errors visible.
- [x] Add lib/core/local_store.dart for both preference keys. Add lib/features/auth/data/session_repository.dart for secure JSON, bearer restoration, anonymous authentication and cleanup. Return Result throughout.
- [x] In lib/features/auth/cubit/login_{cubit,state}.dart capture the choice at submit. Pass it through view/login_screen.dart to cubit/session_cubit.dart. Update session_state.dart for expiry. Guard button and keyboard submissions until local setup finishes.
- [x] Connect restore and logout in lib/app/{app,router}.dart. Extend lib/core/network/api_client.dart with a 401 callback. Map expiry in lib/core/errors/{app_failure,failure_message}.dart and clear stale copy on retry.
- [x] Cover the matrix in test/features/auth/{data,cubit,view}/, test/core/ and test/app/. Use bloc_test and fake services. Assert restored bearer, seeded cleanup, anonymous failure and both messages. Delay secure writes and repeat submit. Delay a 401 until after re-login with the same token. Test restart after failed deletion and logout during pending Firebase sign-in.

**Acceptance Criteria:**

- INV-5: Before configuration, Git shall ignore all four local files. After configuration, git status shall show no generated client config.
- INV-5: The example shall contain placeholders only. The branch secret scan shall report no findings.
- OKR-1: All tests and static analysis shall pass. The emulator shall reproduce both restart paths and logout.

## Implementation Notes

The Firebase project has no registered apps yet. The user must register them. Do not create cloud resources or install global tools. Make local verification possible without real credentials. Keep the Pixel emulator running. Do not stage, commit or push. Use a temporary verified Gitleaks binary if needed. The accounts wizard should offer US-EAST1 for no-cost Storage and keep Mumbai for Firestore. Keep real keys private.

## Plan Change Log

## Review Triage Log

Draft review found two high risks and one medium risk. A failed delete can restore a logged-out merchant. A delayed 401 can end another session. Slow local storage can allow a second submit. Added regression cases for all three. The user authorized continuing after the recommended options.

Quick review, 2026-12-12 (lens: quick, 11 findings):

| # | Finding | Verdict | Route |
|---|---|---|---|
| 1 | Logout restores on relaunch if both the marker write and the secure delete fail | low: needs two independent storage failures; the merchant already sees the incomplete-logout warning with Retry, the agreed fallback | rejected |
| 2 | A hung anonymous sign-in blocks logout cleanup behind the Firebase queue, with no Retry | maybe-false: depends on whether signInAnonymously can hang rather than fail; medium if real | deferred |
| 3 | Firebase init failure is only logged | low: matches the decision that Firebase failure never blocks the merchant; logged in the debug console | rejected |
| 4 | firebase_options.example.dart is not used and its doc implied it was | low: doc comment now says the app reads native config | patched |
| 5 | path_provider added outside the spine Stack | low: needed for the logout marker outside secure storage and shared_preferences; flagged to the user for approval | kept, user to confirm |
| 6 | MemoryStore public members lack doc comments | low | patched |
| 7 | LoginCubit.submit doc comment stale after the busy guard change | low | patched |
| 8 | Two new doc comment lines over 80 characters | low | patched |
| 9 | Stray blank lines and import order in test files | low | patched |
| 10 | Shell test discards the signedIn future | low | patched, now awaited |
| 11 | Plan tasks unticked and verification evidence absent from the diff | false: plan bookkeeping, not a code defect; checks re-run below | rejected |

After patches: flutter analyze --fatal-infos clean, 124 tests pass, git check-ignore matches all four Firebase and wizard paths, Gitleaks finds no leaks in the branch diff or scripts/wizard-accounts.sh.

Firebase setup check, 2026-12-12: the user ran FlutterFire for Android and iOS. Git ignores all three generated files, and Gitleaks finds nothing in firebase.json. The first anonymous sign-in failed for two console reasons. Authentication had not been started, and the Firebase Android key was the Maps key, restricted to Maps only. The user enabled Anonymous sign-in and added the Firebase APIs to that key. After a restart on the Pixel, the remembered session opened the Dashboard and Firebase Authentication listed the anonymous user.

## Design Notes

Reuse the splash startup callback and router redirect. Keep a single secure record so the token and profile cannot diverge. Start anonymous sign-in through the repository without holding Dashboard open on network I/O. Serialize Firebase sign-in and sign-out so late completion cannot undo logout.

The mock reuses its token. Tag requests with the current session generation and expire only that generation once. Forward errors to the original caller.

## Verification

- Run git check-ignore -v on all four paths and inspect git status --short after configuration.
- Run flutter analyze --fatal-infos, flutter test and a redacted Gitleaks scan of changes including untracked candidates.
- Run flutter run --dart-define-from-file=config/dev.json on Android. Kill and relaunch after checked and unchecked login and after logout. Verify the anonymous user in Firebase Authentication.
