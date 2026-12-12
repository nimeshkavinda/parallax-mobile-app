- source_plan: `_bmad-output/initiative-order-shipping-insights/tickets/epic-sign-in/tickets/story-merchant-reaches-the-login-screen-from-a-branded-splash-plan.md`
  summary: Fix the spine Stack note "Removed: material_ui (Material 3 ships with Flutter)" and the memlog decision, since Flutter 3.50.1 deprecates package:flutter/material.dart in favour of material_ui and story 1.1 keeps it.
  evidence: flutter analyze on 3.50.1 reports deprecated_member_use for every package:flutter/material.dart import; the user chose to keep material_ui on 2026-12-12.
- source_plan: `_bmad-output/initiative-order-shipping-insights/tickets/epic-sign-in/tickets/story-merchant-session-persists-and-ends-cleanly-plan.md`
  summary: Logout waits for Firebase sign-out queued behind any pending anonymous sign-in, so a hung sign-in would leave the login button spinning with no Retry.
  evidence: Unverified, medium if real. Settle it by checking whether FirebaseAuth.signInAnonymously can hang offline instead of failing with network-request-failed; if it can, add a timeout to the queued Firebase work.
- source_plan: `_bmad-output/initiative-order-shipping-insights/tickets/epic-sign-in/tickets/story-merchant-session-persists-and-ends-cleanly-plan.md`
  summary: The README setup must say the Xcode project references the gitignored GoogleService-Info.plist, so an iOS build fails until the reviewer runs flutterfire configure, and that the Firebase Android key also needs the Firebase APIs if it is restricted.
  evidence: FlutterFire added the plist to project.pbxproj on 2026-12-12. Anonymous sign-in failed with ACCESS_DENIED on identitytoolkit until the user widened the key's API restrictions.
