- source_plan: `_bmad-output/initiative-order-shipping-insights/tickets/epic-sign-in/tickets/story-merchant-reaches-the-login-screen-from-a-branded-splash-plan.md`
  summary: Fix the spine Stack note "Removed: material_ui (Material 3 ships with Flutter)" and the memlog decision, since Flutter 3.50.1 deprecates package:flutter/material.dart in favour of material_ui and story 1.1 keeps it.
  evidence: flutter analyze on 3.50.1 reports deprecated_member_use for every package:flutter/material.dart import; the user chose to keep material_ui on 2026-12-12.
  resolved: 2026-12-13, spine Stack note and memlog line both say material_ui is kept.
- source_plan: `_bmad-output/initiative-order-shipping-insights/tickets/epic-sign-in/tickets/story-merchant-session-persists-and-ends-cleanly-plan.md`
  summary: Logout waits for Firebase sign-out queued behind any pending anonymous sign-in, so a hung sign-in would leave the login button spinning with no Retry.
  evidence: Unverified, medium if real. Settle it by checking whether FirebaseAuth.signInAnonymously can hang offline instead of failing with network-request-failed; if it can, add a timeout to the queued Firebase work.
- source_plan: `_bmad-output/initiative-order-shipping-insights/tickets/epic-sign-in/tickets/story-merchant-session-persists-and-ends-cleanly-plan.md`
  summary: The README setup must say the Xcode project references the gitignored GoogleService-Info.plist, so an iOS build fails until the reviewer runs flutterfire configure, and that the Firebase Android key also needs the Firebase APIs if it is restricted.
  evidence: FlutterFire added the plist to project.pbxproj on 2026-12-12. Anonymous sign-in failed with ACCESS_DENIED on identitytoolkit until the user widened the key's API restrictions.
- source_plan: none
  summary: The README must say that the Firebase Android API key is shared with the Maps key, and list the APIs its restriction allows, so a reviewer who restricts their own key does not break Firebase sign-in.
  evidence: On 2026-12-12 anonymous sign-in failed with ACCESS_DENIED on identitytoolkit until the shared key's API restrictions added the Firebase APIs.
- source_plan: none
  summary: Before story 5.1, confirm that Cloud Functions deployed in asia-south1 stay inside the Blaze no-cost tier, including Cloud Build and Artifact Registry.
  evidence: User request on 2026-12-12. The spine expects USD 0 but did not check the Functions region's pricing tier.
