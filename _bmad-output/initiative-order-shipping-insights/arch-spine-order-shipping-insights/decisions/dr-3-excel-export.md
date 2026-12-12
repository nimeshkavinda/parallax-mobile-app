---
title: "DR-3: Excel export saved on the device and uploaded to Storage"
template: decision-record
version: 1.4.0
category: decisions
status: final
created: 2026-12-12
updated: 2026-12-12
---

# DR-3: Excel export saved on the device and uploaded to Storage

## Status

Accepted. The user decided on 2026-12-12, with Winston.

## Context

E03-REQ-02 asks for orders exported as an Excel file. The brief suggests Firestore "to store the excel". Firestore stores documents of at most 1 MiB, not files. Cloud Storage for Firebase stores files and needs Blaze (DR-1).

## Options considered

| Option | For | Against |
| --- | --- | --- |
| Build on device, save to Downloads, upload to Storage, metadata in Firestore | Matches Flow 2; answers the Firestore hint with the right tool | Upload code and rules |
| Device only | Least work | Ignores the brief's storage hint |
| Base64 file inside a Firestore document | Follows the hint literally | Misuses Firestore; breaks past 1 MiB |

## Decision

We will build the `.xlsx` on the device with the `excel` package, save it to Downloads, then upload it to `exports/<uid>/` in Cloud Storage and write an `exports/{id}` metadata document (AD-9).

## Consequences

- Easier: the user gets the file even when offline. An upload failure never blocks it and is not shown, only logged (user decision, 2026-12-12).
- Harder: Android Downloads access needs a MediaStore approach, chosen in the E03 story.
- Risk: the `excel` package's last release is 2024-08-20. The E03 story first builds a small file with it. If that fails, it switches to `syncfusion_flutter_xlsio` (from memory, not verified).

## Links

- [Storage needs Blaze](https://firebase.google.com/docs/storage/faqs-storage-changes-announced-sept-2024)
