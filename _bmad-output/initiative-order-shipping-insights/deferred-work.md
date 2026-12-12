- source_plan: `_bmad-output/initiative-order-shipping-insights/tickets/epic-sign-in/tickets/story-merchant-reaches-the-login-screen-from-a-branded-splash-plan.md`
  summary: Fix the spine Stack note "Removed: material_ui (Material 3 ships with Flutter)" and the memlog decision, since Flutter 3.50.1 deprecates package:flutter/material.dart in favour of material_ui and story 1.1 keeps it.
  evidence: flutter analyze on 3.50.1 reports deprecated_member_use for every package:flutter/material.dart import; the user chose to keep material_ui on 2026-12-12.
