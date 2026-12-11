---
title: "System UX: merchant shipping insights app"
template: ux-system
label: "System UX Design"
version: 1.0.0
category: ux-product
companions: [DESIGN.md, EXPERIENCE.md]
status: final
created: 2026-12-11
updated: 2026-12-11
sources:
  - ../initiative-order-shipping-insights.md
  - ../.memlog.md
  - ../../notes/2026-12-11-parallax-selection-test-brief.md
  - Figma YCKFjJZBGxBt7CcfFiVHRj page 0:1
---

# System UX: merchant shipping insights app

## Table of Contents

- [Design brief and foundation](#design-brief-and-foundation): form factor, sources, UI system
- [Visual identity and tokens](#visual-identity-and-tokens): palette, type, radius, assets
- [Information architecture](#information-architecture): surfaces and navigation
- [Component and state patterns](#component-and-state-patterns): components, empty, loading and error states
- [Interaction and accessibility](#interaction-and-accessibility): gestures, voice, legibility floor
- [Key system flows](#key-system-flows): five flows, one per epic
- [Artifacts and handoffs](#artifacts-and-handoffs): Figma exports and assets
- [Open questions](#open-questions)

## Design brief and foundation

The two contracts are [DESIGN.md](DESIGN.md) (visual tokens) and [EXPERIENCE.md](EXPERIENCE.md) (behavior). They serve the [initiative](../initiative-order-shipping-insights.md), all five epics, E01 to E05. The form factor is one 375x812 phone layout, light mode only, with Android as the demo platform. This creates a new brand layer from the Figma, with no inherited brand kit. The base UI system is Material 3, with `fl_chart` for the one chart.

Decisions, 2026-12-11, made with the user:

- **Merchant logo:** a brand slot. One logo asset and one display name live in one config file, filled with a neutral demo wordmark. The "Powered by curfox.lk" footer stays as text. The real Curfox logo stays out of the public repo.
- **Dashboard widget library:** Material 3 widgets themed from DESIGN.md, plus `fl_chart` (MIT license) for the status ratio ring. Winston may revisit this in architecture.
- **Screens missing from the Figma** (splash, drawer, add remark, tracking map, error states) are specified from existing Figma patterns, with no new mockups.
- **Dashboard cards** copy Dashboard 4 exactly: Orders and Finance cards at radius 8 with no shadow, the Status Statistics card at radius 16 with a shadow.
- **Status colors** for Draft, Rescheduled and Failed To Deliver use the unused legend colors.
- **Low-contrast Figma colors** (soft link, hint) stay as drawn.
- **The bell** opens a Notifications list of status-change pushes.
- **The password field** gets a show/hide eye toggle.
- **My Orders tile icons** stay as drawn.
- **Copy fixes:** "Forgot password?" and "Powered by curfox.lk".
- **Figma art** (Icons8 icons, the delivery illustration) is committed with an Icons8 credit in the README. The stock avatar photo is not shipped.
- **Font:** Inter, confirmed from Figma, bundled as asset files.

## Visual identity and tokens

All colors were sampled from the Figma exports and the palette board: the gradient `#033D8C` to `#0598D1`, brand blue `#1E73BE`, page `#F9FCFE`, and cyan accent `#42BFEC`. There are three status chip pairs and a nine-color status legend. Radius 8 is for controls, rows and the two flat Dashboard stat cards (as drawn). Radius 16 is for tiles, the status summary card and sheets. Type is Inter, confirmed from Figma, with the font files bundled in the app. The asset map links each Figma icon layer to a file name. See [DESIGN.md](DESIGN.md).

## Information architecture

The app has a splash screen, then login, then a drawer shell with Dashboard and My Orders. Status Statistics, order lists, the detail sheet, add remark and the tracking map all push onto the stack. Modals go one level deep at most. See [EXPERIENCE.md#information-architecture](EXPERIENCE.md#information-architecture) and the [status vocabulary](EXPERIENCE.md#status-vocabulary).

## Component and state patterns

[EXPERIENCE.md#component-patterns](EXPERIENCE.md#component-patterns) gives the behavior of each Figma component, plus the new ratio ring, add-remark form and map. [EXPERIENCE.md#state-patterns](EXPERIENCE.md#state-patterns) covers loading, empty, error, offline, session expiry and the permission states. These meet the initiative's rule that failures show a message instead of crashing (INV-4).

## Interaction and accessibility

The voice is plain and specific, with no exclamation marks. Two Figma typos are fixed in the copy. No formal accessibility standard was requested. The floor is: semantic labels on icon buttons, 48dp tap targets, a text scale of 1.3 without overflow, and status never shown by color alone. See [EXPERIENCE.md#accessibility-floor](EXPERIENCE.md#accessibility-floor).

## Key system flows

There are five flows with the protagonist Nadeesha: morning check (E01, E02), export cancelled orders (E03), read and add a remark (E03), track an order (E04), and status push (E05). See [EXPERIENCE.md#key-flows](EXPERIENCE.md#key-flows).

## Artifacts and handoffs

- The Figma frame exports and four annotated board captures are in `figma/`. This folder is gitignored because the design belongs to Parallax. The frame-to-file table is in [EXPERIENCE.md#foundation](EXPERIENCE.md#foundation).
- The 17 raster assets downloaded from the Figma are in `figma/assets/`. They are mapped in the asset map in DESIGN.md Components.
- No mockups were made. When DESIGN.md or EXPERIENCE.md conflicts with a Figma frame, the two contracts win.

## Open questions

None. Every doubt raised during the run was answered by the user on 2026-12-11.
