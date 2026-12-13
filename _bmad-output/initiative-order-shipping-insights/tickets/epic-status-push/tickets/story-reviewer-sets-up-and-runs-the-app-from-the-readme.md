---
id: 4
type: story
title: "Reviewer sets up and runs the app from the README"
parent: epic-status-push
covers: [REQ-02, REQ-03, REQ-04, REQ-05]
okrs: [OKR-1]
invariants: [INV-5]
context: [_bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md, _bmad-output/initiative-order-shipping-insights/initiative-order-shipping-insights.md]
after: [2, '2.2', '3.2', '3.4', '4.1']
refined: true
hitl: true
risk: high
---

# Reviewer sets up and runs the app from the README

## Description

The README lets a reviewer configure the mock and their own Firebase project and run the app, explains the approach, challenges and known limits, and lists covered and uncovered requirements. The pre-ship gate passes, and a person publishes the repository.

## Requirements

- **REQ-02, Setup:** The README shall give the steps to run the app: Flutter version, `config/dev.json` from its example, and `--dart-define-from-file`.
- **REQ-02, Mock:** The README shall explain importing `postman/`, creating the mock server, and the body-matching login examples.
- **REQ-02, Mock link:** The README shall link the Postman mock server or its public collection.
- **REQ-02, Firebase:** The README shall tell a reviewer to run `flutterfire configure` against their own Firebase project, using `lib/firebase_options.example.dart` as the shape.
- **REQ-02, Functions:** The README shall explain setting `STATUS_API_KEY`, deploying the Functions, and sending a status change from Postman.
- **REQ-02, Maps:** The README shall explain adding a restricted Maps key to `android/local.properties`.
- **REQ-03, Approach:** The README shall describe the layering, data sources and status push flow, citing the architecture decisions.
- **REQ-03, State sentence:** The README shall state "State management uses Cubit from `flutter_bloc`, the bloc library's lighter API".
- **REQ-03, Challenges:** The README shall describe the challenges faced during the build.
- **REQ-03, Known limits:** The README shall list: no merchant isolation in Firebase, with custom tokens carrying a `merchantId` claim as the production fix.
- **REQ-03, More limits:** The README shall list no App Check, a static mock token, and `updateOrderStatus` trusting the caller's merchantId.
- **REQ-04, Coverage:** The README shall list covered and uncovered requirements in separate lists, naming each cut taken from the cut order.
- **INV-2, Credit:** The README shall credit Icons8 with a link.
- **INV-5, Secret scan:** A `gitleaks` scan of the full git history shall report no findings.
- **OKR-1, Analyze:** `flutter analyze` shall report no issues.
- **OKR-1, Tests:** `flutter test` and the Functions tests shall pass.
- **OKR-1, Run-through:** EXPERIENCE Flows 1 to 5 shall run on the Android emulator against the mock, skipping only steps owned by cut stories.
- **REQ-05, Public repo:** The source code shall be in a public GitHub repository.

## Invariants & Boundaries

- Binding invariants: `INV-5` (Secrets)
- Run this story last: when it starts, each of stories 3.3, 3.5 and 5.3 is done or dropped, so the coverage lists match what was built and cut.
- Out of this story: any feature work; a gap found here goes back to its story.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-02 | A clean clone, a new Firebase project, only the README | App runs on the emulator | Dry run by the builder |
| REQ-03, REQ-04 | Read the README | State sentence, limits, challenges, two coverage lists | Review against this story |
| INV-5 | Secret scan over all history | No findings | CLI |
| OKR-1 | `flutter analyze`, `flutter test`, Functions tests | Clean and green | CLI |
| OKR-1 Excellent | `flutter build ios --simulator` and a run | App opens on the iOS simulator | Optional stretch |
| REQ-05 | Open the repository URL signed out | Repository visible | Browser |

Verify: Following only the README on a clean clone with their own Firebase project, a reviewer runs the app; `flutter analyze`, `flutter test`, the Functions tests and a secret scan all pass.

## References

- parent: _bmad-output/initiative-order-shipping-insights/tickets/epic-status-push/epic-status-push.md, section Requirements
- parent: _bmad-output/initiative-order-shipping-insights/initiative-order-shipping-insights.md, sections Done when and Boundaries
- architecture: _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md (AD-5, AD-6, AD-10, sections Structural seed and operations, Cut order)
- design: _bmad-output/initiative-order-shipping-insights/ux-system-order-shipping-insights/DESIGN.md, section Components (asset map, Icons8)

## Notes

- The person step before the secret scan: install gitleaks with `brew install gitleaks`; it is not installed yet and the spine does not list it.
- The person steps at submission: make the repository public, protect `main`, and email the link to hr@parallax.lk by end of day 2026-12-14 +0530.
- Decision: 2026-12-12, agreed with the user before slicing. The README states the Cubit sentence word for word, lists the known limits with the custom-token fix, and credits Icons8.
- High risk: beyond the criteria, have someone other than the builder follow the README setup once.
- Skills: firebase-basics, dart-run-static-analysis. Run `dart-run-static-analysis` before the PR.
