---
name: Curfox Merchant (demo)
description: Visual tokens for the merchant shipping insights app, taken from the Parallax Figma "Assignment-for-App-Candidate". Light mode only, 375x812 Android-first phone frames.
status: final
updated: 2026-12-11
colors:
  # Raw brand values, from the Figma palette board (Login 12 board)
  brand-navy: '#033D8C'
  brand-cyan: '#0598D1'
  brand-blue: '#1E73BE'
  white: '#FFFFFF'
  # Semantic
  surface-page: '#F9FCFE'
  surface-card: '{colors.white}'
  surface-tint: '#ECF7FE'
  surface-chip: '#F8FAFF'
  scrim: '#CDD4D9'
  ink-primary: '#000000'
  ink-secondary: '#6C6868'
  ink-muted: '#606060'
  ink-hint: '#BDB7B7'
  ink-footer: '#979797'
  ink-on-brand: '{colors.white}'
  ink-logo: '#16487D'
  line-input: '#666666'
  accent: '#42BFEC'
  link: '#7294EB'
  link-soft: '#6ACCF5'
  # Order status chips (Merchant Orders 3)
  chip-confirmed-bg: '#D5EEF8'
  chip-confirmed-ink: '{colors.brand-blue}'
  chip-cancelled-bg: '#FAD6CB'
  chip-cancelled-ink: '#822E22'
  chip-delivered-bg: '#E2FCE4'
  chip-delivered-ink: '#19813C'
  chip-neutral-bg: '{colors.surface-chip}'
  chip-neutral-ink: '{colors.ink-muted}'
  tag-bg: '#FEEAEA'
  tag-ink: '#B42323'
  # Status icon legend (Dashboard 6 board), in legend order
  status-1: '#8077EE'
  status-2: '#F3A34F'
  status-3: '#58C373'
  status-4: '#8FEFE3'
  status-5: '#4297CE'
  status-6: '#DC772C'
  status-7: '#53CC49'
  status-8: '#E7EA54'
  status-9: '#EB73F8'
  danger: '#EA5455'
gradients:
  brand: 'linear, top-left to bottom-right, {colors.brand-navy} to {colors.brand-cyan}'
typography:
  # Verified from Figma get_design_context on Dashboard 4 (17:1045); line height is Figma "normal".
  app-title: { fontFamily: Inter, fontSize: 20px, fontWeight: 700 }
  screen-title: { fontFamily: Inter, fontSize: 18px, fontWeight: 500 }
  card-title: { fontFamily: Inter, fontSize: 16px, fontWeight: 500 }
  stat-value: { fontFamily: Inter, fontSize: 24px, fontWeight: 800 }
  stat-value-sm: { fontFamily: Inter, fontSize: 20px, fontWeight: 800 }
  stat-label: { fontFamily: Inter, fontSize: 16px, fontWeight: 500 }
  body: { fontFamily: Inter, fontSize: 14px, fontWeight: 400 }
  body-strong: { fontFamily: Inter, fontSize: 14px, fontWeight: 500 }
  caption: { fontFamily: Inter, fontSize: 12px, fontWeight: 400 }
  button: { fontFamily: Inter, fontSize: 16px, fontWeight: 500 }
  link-soft: { fontFamily: Inter, fontSize: 16px, fontWeight: 500 }
  footer: { fontFamily: Inter, fontSize: 11px, fontWeight: 700 }
rounded:
  sm: 8px
  lg: 16px
  full: 9999px
spacing:
  '1': 4px
  '2': 8px
  '3': 12px
  '4': 16px
  '5': 24px
  '6': 32px
  margin-screen: '{spacing.4}'
elevation:
  card: '0 4px 4px rgba(0, 0, 0, 0.10)'
  button: '0 4px 12px rgba(5, 152, 209, 0.35)'
components:
  app-bar: { background: '{colors.surface-card}', title: '{typography.app-title}', icon-color: '{colors.ink-primary}', height: 56px }
  back-header: { title: '{typography.screen-title}', icon-color: '{colors.ink-primary}' }
  button-primary: { background: '{gradients.brand}', text: '{typography.button}', text-color: '{colors.ink-on-brand}', radius: '{rounded.sm}', height: 44px, shadow: '{elevation.button}' }
  text-field: { underline: '{colors.line-input}', hint: '{colors.ink-hint}', icon-color: '{colors.ink-muted}', text: '{typography.body}' }
  link: { color: '{colors.link}', text: '{typography.body}' }
  link-soft: { color: '{colors.link-soft}', text: '{typography.link-soft}' }
  stat-card: { background: '{colors.surface-card}', radius: '{rounded.sm}', shadow: none, padding: '{spacing.4}', title: '{typography.card-title}' }
  status-summary-card: { background: '{colors.surface-card}', radius: '{rounded.lg}', shadow: '{elevation.card}', height: 66px, title: '{typography.card-title}' }
  stat-item: { icon-size: 45px, value: '{typography.stat-value}', value-finance: '{typography.stat-value-sm}', label: '{typography.stat-label}', label-color: '{colors.ink-secondary}' }
  status-tile: { background: '{colors.surface-card}', radius: '{rounded.lg}', shadow: '{elevation.card}', size: 144px, value: '{typography.stat-value}', label: '{typography.stat-label}' }
  status-accordion: { background: '{colors.surface-card}', radius: '{rounded.sm}', shadow: '{elevation.card}', badge-size: 40px, inner-tile: '{colors.surface-tint}', inner-radius: '{rounded.lg}' }
  order-row: { background: '{colors.surface-card}', radius: '{rounded.sm}', shadow: '{elevation.card}', height: 56px, id-text: '{typography.body-strong}', id-color: '{colors.ink-muted}' }
  status-chip: { radius: '{rounded.full}', text: '{typography.caption}', padding-x: '{spacing.3}' }
  detail-sheet: { background: '{colors.surface-card}', radius: '{rounded.lg}', backdrop: '{colors.scrim}', inset: '{spacing.3}' }
  tabs: { text: '{typography.body}', indicator: '{colors.accent}', indicator-height: 3px }
  timeline: { dot: '{colors.accent}', dot-size: 14px, line: '{colors.accent}', line-width: 2px }
  tag-chip: { background: '{colors.tag-bg}', text-color: '{colors.tag-ink}', radius: '{rounded.sm}', text: '{typography.caption}' }
  footer: { text: '{typography.footer}', color: '{colors.ink-footer}' }
  brand-slot: { wordmark-color: '{colors.ink-logo}', max-height: 48px }
---

## Brand & Style

This is a white-label merchant app on Curfox, Parallax's delivery management platform. A courier company's logo sits in a **brand slot**, and every screen carries the footer text "Powered by curfox.lk". Source of truth: the Figma file "Assignment-for-App-Candidate" (draft copy `YCKFjJZBGxBt7CcfFiVHRj`, page `0:1`). Local exports live in the gitignored `figma/` folder.

The look is clean and bright. Pale blue-white page, white rounded cards with soft shadows, full-color 3D-style icons for statistics, and one strong brand gradient used for the primary action. It is a utility app for checking numbers quickly, so the numbers are the biggest type on every screen.

The brand slot holds one logo asset and one display name, set in one config file. For the demo it shows a neutral wordmark in `{colors.ink-logo}`. Do not ship the real Curfox logo, because the repo becomes public.

Flutter mapping, for a React Native reader: `colors`, `typography` and `rounded` become one `ThemeData` (with a `ColorScheme` and `TextTheme`), which is the Flutter version of a styled-components theme object. Tokens Material has no slot for (status chip colors, the gradient, the tint surfaces) go in a `ThemeExtension`, read with `Theme.of(context).extension<AppColors>()`, like a custom key on an RN theme read through `useTheme()`.

## Colors

- **Brand gradient** (`{colors.brand-navy}` to `{colors.brand-cyan}`) is used only on primary buttons (Log In, Submit). Figma board: Login 12 palette, labelled "Linear".
- **Brand blue** (`{colors.brand-blue}`) is the Confirmed chip text and the strongest flat brand color. Use it for selected states that are not the gradient.
- **Page** (`{colors.surface-page}`) is behind every signed-in screen. Login is plain white.
- **Accent cyan** (`{colors.accent}`) is for tab indicators and timeline dots and lines in the order detail sheet.
- **Soft link** (`{colors.link-soft}`) is for "show details" and "see more". **Link** (`{colors.link}`) is for "Forgot password?".
- **Scrim** (`{colors.scrim}`) greys the page behind the detail sheet.
- **Status chips** use paired background and text colors: Confirmed blue, Cancelled red-brown, Delivered green (Merchant Orders 3). Statuses without a drawn chip use the neutral pair.
- **Status legend** `status-1` to `status-9` color the round status badges on Status Statistics. Mapping is in `EXPERIENCE.md#status-vocabulary`.
- **Danger** (`{colors.danger}`) is for error text and the Cancelled badge.

Contrast note: soft link, hint text and the footer are below 3:1 on white in the Figma. They stay as drawn (INV-2, user decision), but never use them for body text or error messages.

## Typography

One family, Inter, confirmed from the Figma file (Dashboard 4). Bundle the Inter font files as assets, so the app does not download them at runtime. The scale is small. Stat values (`{typography.stat-value}`, ExtraBold 24) are the largest text on a screen. Finance Statistics values are a step smaller (`{typography.stat-value-sm}`, ExtraBold 20), as drawn. Labels under values use `{typography.stat-label}` in `{colors.ink-secondary}`. Order history status lines are uppercase, as drawn (View Order Details 5). Nothing else is.

## Layout & Spacing

Frames are 375x812. Screen side margin is `{spacing.margin-screen}`. Stacked cards are `{spacing.4}` apart. Inside a card, use `{spacing.2}` between label and value and `{spacing.4}` padding. The status tile grid (Merchant Orders 8) has two columns of 144px tiles with about 32px gutter. Use a 2-column `GridView`, not fixed widths. Lay everything out in a single column and scroll vertically.

## Elevation & Depth

Two levels only. Status tiles, order rows, accordion items and the Status Statistics summary card use `{elevation.card}`. The Orders and Finance Statistics cards on the Dashboard are flat white with no shadow, as drawn in Dashboard 4. The primary button has a blue glow, `{elevation.button}`. The detail sheet is not a shadow layer. It is a white card over `{colors.scrim}`.

## Shapes

Radius 8 (`{rounded.sm}`) for buttons, inputs, order rows, accordion items, tag chips (Figma annotation "Corner radius = 8" on Log In), and the Orders and Finance Statistics cards on the Dashboard (Dashboard 4 as drawn, by user decision). Radius 16 (`{rounded.lg}`) for the Status Statistics summary card, status tiles, the inner tiles of an open accordion, and the detail sheet (annotations "Corner radius = 16" on Dashboard 6, Merchant Orders 8 and View Order Details 7). Status chips are pills (`{rounded.full}`). Status badges are circles.

## Components

- **App bar.** Hamburger left, centered title, bell right, white. Dashboard 4, Merchant Orders 3 and 8.
- **Back header.** Chevron and screen title under the app bar, with an optional trailing action such as the download icon on All Orders (Merchant Orders 3).
- **Primary button.** Full-width gradient, radius 8, white label, blue glow (Login 12, forgot password dialog).
- **Text field.** Underline only, leading outline icon, grey hint (Login 12). Error text sits under the line in `{colors.danger}`.
- **Stat card.** White radius-8 card with no shadow, a centered `{typography.card-title}` and a grid of stat items, two per row: icon, value, label (Dashboard 4). The Status Statistics summary card is different: radius 16 with a shadow, one icon, the title and a "show details" soft link.
- **Status tile.** A 144px square card with icon, value and status name. The My Orders landing is a 2-column grid of these (Merchant Orders 8).
- **Status accordion.** White row with a colored circular badge, the status name and a chevron. Open, it shows two tinted inner tiles ("No of Orders", "Delivery Charge") and a "Ratio" line (Dashboard 6).
- **Order row.** White row with the order id, a status chip and a kebab menu (Merchant Orders 3).
- **Detail sheet.** A white radius-16 card inset over the scrim, with a close X at top right. It holds either the order summary timeline (View Order Details) or three tabs: Order History, Invoice History, General Remark (View Order Details 5, 6, 7).
- **Timeline.** Cyan dots joined by a cyan line, with one block of content per dot (View Order Details 5, 6, 7).
- **Tag chip.** Red-tinted label such as "No Specified Tags" (View Order Details 7).
- **Footer.** Centered "Powered by curfox.lk" at the bottom of scrolling content, on Dashboard 4 and Dashboard 6.
- **Asset map.** The raster art was downloaded from the Figma into `figma/assets/` (gitignored). The build copies the files it uses into `assets/images/` under the names below, and commits them, because they come with Parallax's assignment Figma (user decision). Most layer names start with `icons8-`, so the icons come from Icons8, and the README credits Icons8 with a link, as their free license requires. Line icons (hamburger, bell, back, chevrons, kebab, close, mail) use Material Icons, not the Figma SVGs.

  | File | Figma layer | Used on |
  | --- | --- | --- |
  | `icon-orders-count.png` | icons8-money-bag | Orders Count, All Orders tile |
  | `icon-delivery-charge-exchange.png` | icons8-money-exchange | Total Delivery Charge, Draft tile |
  | `icon-invoice-value.png` | icons8-tax | Invoice value, Confirmed tile |
  | `icon-pending-invoice.png` | icons8-analytics | Pending Invoice, Cancelled tile |
  | `icon-paid-coins.png` | icons8-coins | Paid Invoice value, Delivered and Rescheduled tiles |
  | `icon-approved.png` | icons8-approval | Approved Invoice, Partially Delivered and Failed To Deliver tiles |
  | `icon-status-statistics.png` | icons8-purchase-order | Status Statistics card |
  | `icon-orders-count-down.png` | icons8-sign-in | "No of Orders" inner tile |
  | `icon-delivery-charge.png` | icons8-cash | "Delivery Charge" inner tile |
  | `icon-order-receipt.png` | Untitledrr | Order summary in the detail sheet |
  | `icon-download.png` | icons8-download | Excel download action |
  | `icon-password-lock.png` | icons8-password | Password field |
  | `avatar-admin.png` | icons8-user | Actor avatar in history timelines |
  | `illustration-delivery-640.png` | delivery-boy | Login, under the form (a 320 version and an animated GIF also exist) |
  | `avatar-photo-stock.png` | avatar in View Order Details 5 | Not shipped. It is a stock photo of a real person, so use `avatar-admin.png` instead |

  The Figma reuses some icons on tiles with unrelated meanings (coins for Rescheduled, a check badge for Failed To Deliver). These pairings stay as drawn (user decision).
- **Ratio ring** (new, from the `fl_chart` decision). A 24px ring next to the "Ratio : 67%" text in an open status accordion, stroked in that status's legend color over `{colors.surface-tint}`. The text stays.

## Do's and Don'ts

| Do | Don't |
| --- | --- |
| Use the gradient only on primary buttons | Put the gradient on cards, headers or chips |
| Read every color and radius from the theme | Hardcode hex values in widgets |
| Keep radius 8 for controls and rows, 16 for cards and sheets | Invent other radii |
| Keep "Powered by curfox.lk" as text | Add a Curfox logo image |
| Put the merchant logo only in the brand slot | Hardcode a logo on individual screens |
| Keep soft link and hint colors for secondary text | Use them for errors or body copy |
