---
title: Reviewer setup and Android release
type: chore
ticket: 4
created: '2026-12-13'
status: built
baseline_revision: '9a9230bb3a11b753f7fcbc72c931a4aabd20af4b'
route: full
route_source: pinned
risk: high
review: quick
review_source: auto
lenses_ran: [quick]
review_loop_iteration: 1
followup_review_recommended: false
context: [_bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md, _bmad-output/initiative-order-shipping-insights/initiative-order-shipping-insights.md, _bmad-output/initiative-order-shipping-insights/tickets/epic-status-push/tickets/story-reviewer-sets-up-and-runs-the-app-from-the-readme.md, .claude/skills/firebase-basics/SKILL.md, .claude/skills/dart-run-static-analysis/SKILL.md]
warnings: []
deferred: []
---

<intent-contract>

## Intent

**Traces:** REQ-02, REQ-03, REQ-04, REQ-05, INV-5, OKR-1

**Problem:** Reviewers lack setup instructions and release builds still use debug signing.

**Approach:** Replace the placeholder README and prepare a signed APK workflow. The owner controls credentials and publication.

## Boundaries & Constraints

**Always:** INV-5 keeps personal details, keys and local config out of Git. Use Astra only. Keep the exact Cubit sentence and Icons8 link.

**Never:** No feature work, device use by builders, cloud calls, real signing keys, publication, Git operations that modify the index or history, global installs or edits to local wizards. The orchestrator handles the wizard, tracker, device, history scan and signing tests separately.

## I/O & Edge-Case Matrix

| ID | Scenario | Input | Expected | Failure |
|---|---|---|---|---|
| REQ-02 | Clean checkout | Example configuration | Android builds without private files | Document missing services |
| REQ-03, REQ-04 | Review | README | Setup, decisions, challenges, demo limits and two coverage lists | Check links and exact text |
| INV-5 | Missing signing input | Release build | Fail before distribution | Debug build remains available |
| OKR-1 | Demo | Local checks and emulator | Tests pass and flows recorded | Flag pending live checks |
| REQ-05 | Publication | No approval | Repository remains private | Owner checks access after approval |

</intent-contract>

## Code Map

- README.md replaces boilerplate. Use .git/parallax-release/README.md as a starting point and postman/README.md for the contract.
- android/app/build.gradle.kts uses .git/parallax-release/signing.patch. Preserve Maps, desugaring and SDK levels. Remove obsolete template comments.
- .github/workflows/release.yml starts from .git/parallax-release/release.yml. Keep its six secret names, tag gate, certificate check, cleanup and separate publish permissions.

## Tasks & Acceptance

- [x] When following README.md, a reviewer can run with their own mock, configure Firebase and restricted Maps, and demonstrate a status change. Link the bundled public collection file, never the private config. Describe Android setup and release signing. Cover every item in the ticket including cuts, security and cost limits. Use npx -y firebase-tools@latest for CLI commands.
- [x] When a maintainer tags a main release, CI builds with the upload key and verifies the APK. Without credentials release fails closed.
- [x] Record separate manual gates for hosted sync, live push, independent walkthrough, privacy, public access and release.

## Implementation Notes

The clean checkout skipped the Auth emulator. Explicit Auth and Firestore ports in firebase.json fixed the rules test. The hosted demo link returned nine orders. Its tracking route still needs a collection sync. The README also links the collection for independent setup.

A clean source export with example data built a debug APK. A release without credentials stopped at the signing guard. A temporary upload key produced a release APK with normal font subsetting and a matching certificate digest. This APK is for verification only. The installed Android debug app restored the dashboard and requested notification permission.


## Plan Change Log

## Review Triage Log

Three findings, all patched.

- Medium. Keep the status and push plans at built until the deployed demo confirms delivery.
- High. Validate the hosted URL and merchant name before signing. The workflow filter accepted local configuration and rejected an empty object, a blank brand and the placeholder.
- Low. Document the certificate conflict between the debug and release packages and the data loss from uninstalling.


## Verification

Run actionlint, dart analyze --fatal-infos, flutter analyze --fatal-infos, flutter test, and npm test in functions after npm ci. The orchestrator runs clean checkout builds, history scans, rules and device checks. Report pending owner steps.


## Auto Run Result

Status: built

Dart and Flutter analysis, actionlint, 347 Flutter tests, 49 Functions tests and the Firestore rules test passed. Gitleaks found nothing in branch, tag and remote history. A local orchestration checkpoint outside those histories contains a synthetic test key. No history was rewritten.

Owner checks remain open for hosted sync, live push, the production signing certificate, independent setup, publication and release. Earlier Android runs verified dashboard navigation, workbook contents, session remarks and tracking. The Pixel lacked a spreadsheet viewer. The demo has not passed the live push gate.
