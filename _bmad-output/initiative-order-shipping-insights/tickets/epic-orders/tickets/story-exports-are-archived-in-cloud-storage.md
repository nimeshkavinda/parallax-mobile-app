---
id: 3
type: story
title: "Exports are archived in Cloud Storage"
parent: epic-orders
covers: [E03-REQ-02]
okrs: [OKR-1]
invariants: [INV-4, INV-5]
context: [_bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md, _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/decisions/dr-3-excel-export.md]
after: [2]
refined: true
hitl: false
risk: low
---

# Exports are archived in Cloud Storage

## Description

After story 2's local save, each export is also uploaded to Cloud Storage with a Firestore metadata document, without blocking or failing the local save. This is cut order 1: dropping it leaves story 2's local save as the whole export.

## Requirements

- **E03-REQ-02 — Upload:** WHEN the local save succeeds, `ExportRepository` shall upload the file bytes to `exports/<uid>/<timestamp>-<status>.xlsx` in Cloud Storage, with story 2's status slug.
- **E03-REQ-02 — Metadata:** WHEN the upload succeeds, `ExportRepository` shall write `exports/{id}` with uid, merchantId, status, rowCount, storagePath and createdAt.
- **INV-4 — Log failure:** IF the upload or the metadata write fails, THEN `ExportRepository` shall log the failure.
- **INV-4 — Silent failure:** IF the upload or the metadata write fails, THEN the app shall show no error to the merchant.
- **E03-REQ-02 — No wait:** The success snackbar from story 2 shall appear without waiting for the upload.
- **AD-5 — Storage rule:** `storage.rules` shall allow writes under `exports/{uid}/` only when uid equals the caller's uid, the size is under 5 MB and the content type is `application/vnd.openxmlformats-officedocument.spreadsheetml.sheet`.
- **AD-5 — Metadata rule:** `firestore.rules` shall allow creating an `exports` document only when its uid equals the caller's uid.
- **OKR-1 — Tests:** `flutter test` shall pass with `bloc_test` or unit cases showing an upload failure leaves the export result successful.

## Invariants & Boundaries

- Binding invariants: `INV-4` (Failures), `INV-5` (Secrets)
- Must not change: story 2's success and failure copy.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| Upload | Export the Cancelled list | File under `exports/<uid>/`; matching `exports` document | Firebase console |
| Silent failure | Network off after the save | Local success snackbar; no error shown; failure logged | Emulator run; unit test |
| Storage rule | Write to another uid's folder, or a 6 MB file | Denied | Rules emulator test or console Rules Playground |

Verify: After an export on the emulator, the Firebase console shows the file under `exports/<uid>/` and a matching `exports` document; with the network off, the local save still succeeds with no error shown.

## References

- parent — _bmad-output/initiative-order-shipping-insights/tickets/epic-orders/epic-orders.md, section Requirements
- architecture — _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/arch-spine-order-shipping-insights.md (AD-5, AD-9, section Cut order)
- architecture — _bmad-output/initiative-order-shipping-insights/arch-spine-order-shipping-insights/decisions/dr-3-excel-export.md

## Notes

- Decision: 2026-12-12, user confirmed (memlog). A failed upload is logged and not shown; exports are capped at 5 MB.
- Skills: firebase-basics, firebase-firestore, firestore-rules-creation, dart-add-unit-test, dart-run-static-analysis. Run `dart-run-static-analysis` before the PR.
