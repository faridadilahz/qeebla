---
name: "Qeebla"
description: "A serene, minimalist Islamic mobile design system pairing deep emerald green, warm Claude orange accents, and burnished gold on an alabaster off-white canvas."
---

## Overview

Qeebla is a modern, minimalist Islamic utility app designed for daily spiritual clarity—combining a precision Qibla compass and local prayer schedule without visual noise or clutter. The interface evokes quiet architectural calm: generous off-white breathing room, crisp geometric typography in **Geist**, warm **Claude Orange** (`#D97757`) focal anchors, and burnished gold for the Kaaba needle.

The target audience is modern mobile users seeking a distraction-free, trustworthy daily companion for Qibla direction and prayer times (configured here for Jakarta / WIB). Every screen prioritizes one primary focal point—either the circular compass dial or the active prayer countdown—supported by clean tabular figures and restrained, tactile surfaces.

## Colors

The palette centers on **Claude Orange** (`#D97757`) as its signature warm terracotta-orange identity, paired with deep espresso ink (`#390B00`) for high-contrast legibility, **Kaaba Gold** (`#C89B3C`) reserved for the Qibla bearing needle, and warm **Alabaster Off-White** (`#FBF9F5`) surfaces.

- **Claude Orange (`#D97757`):** Anchors hero countdown cards, active navigation tabs, live indicators, and next-prayer highlights. Pair `bg-claude-orange` with `text-on-claude-orange` (`#390B00`) to meet WCAG AA contrast.
- **Terracotta Primary (`#99462A`):** Provides accessible dark-orange text and icon contrast on off-white surfaces.
- **Kaaba Gold (`#C89B3C`):** Dedicated exclusively to the Qibla needle and Kaaba direction indicator on the compass dial.
- **Alabaster Surfaces:** Layered warm off-white tiers (`surface`, `surface-container-low`, `surface-container`) separate cards from the canvas without heavy borders.

```yaml
colors:
  claude-orange: "#D97757"
  claude-orange-tint: "#FFEDE8"
  on-claude-orange: "#390B00"
  kaaba-gold: "#C89B3C"
  kaaba-gold-tint: "#FFEFD6"
  on-kaaba-gold: "#261900"
  light:
    primary: "#99462A"
    on-primary: "#FFFFFF"
    primary-container: "#D97757"
    on-primary-container: "#390B00"
    secondary: "#805345"
    on-secondary: "#FFFFFF"
    secondary-container: "#FFC4B2"
    on-secondary-container: "#541400"
    tertiary: "#7B5900"
    on-tertiary: "#FFFFFF"
    tertiary-container: "#FFDEA4"
    on-tertiary-container: "#261900"
    error: "#BA1A1A"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#93000A"
    background: "#FBF9F5"
    on-background: "#1B1C1A"
    surface: "#FBF9F5"
    surface-dim: "#DBDAD6"
    surface-bright: "#FBF9F5"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#F5F3EF"
    surface-container: "#EFEEEA"
    surface-container-high: "#EAE8E4"
    surface-container-highest: "#E4E2DE"
    on-surface: "#1B1C1A"
    surface-variant: "#F8DDD5"
    on-surface-variant: "#55433D"
    outline: "#88726C"
    outline-variant: "#DBC1B9"
    inverse-surface: "#30312E"
    inverse-on-surface: "#F2F0ED"
    inverse-primary: "#FFB59E"
```

## Typography

**Geist** serves as the unified typeface across both `headline` and `body` roles, delivering geometric clarity, open counters, and crisp numeral legibility at both display and list sizes. **Spline Sans Mono** is available for technical coordinate readouts. All degrees, countdowns, and prayer timestamps must use `tabular-nums` so digits align vertically and never jitter.

```yaml
typography:
  display-lg:
    fontFamily: "Geist"
    fontSize: 44px
    fontWeight: 700
    lineHeight: 48px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Geist"
    fontSize: 32px
    fontWeight: 700
    lineHeight: 38px
    letterSpacing: -0.5px
  headline-lg:
    fontFamily: "Geist"
    fontSize: 34px
    fontWeight: 700
    lineHeight: 40px
    letterSpacing: -0.25px
  headline-lg-mobile:
    fontFamily: "Geist"
    fontSize: 24px
    fontWeight: 700
    lineHeight: 30px
    letterSpacing: -0.25px
  headline-md:
    fontFamily: "Geist"
    fontSize: 20px
    fontWeight: 600
    lineHeight: 28px
    letterSpacing: -0.15px
  title-lg:
    fontFamily: "Geist"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: 0px
  title-md:
    fontFamily: "Geist"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Geist"
    fontSize: 16px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  body-md:
    fontFamily: "Geist"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Geist"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0.1px
  label-md:
    fontFamily: "Geist"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.2px
  label-sm:
    fontFamily: "Geist"
    fontSize: 11px
    fontWeight: 600
    lineHeight: 14px
    letterSpacing: 0.4px
  mono-md:
    fontFamily: "Spline Sans Mono"
    fontSize: 13px
    fontWeight: 500
    lineHeight: 18px
    letterSpacing: 0px
```

## Layout & Spacing

Qeebla uses a mobile-first single-column layout (`390px` base viewport) built on a strict `4px` / `8px` spacing scale. Outer screen margins stay at `20px`–`24px`, while internal card padding uses `16px` or `20px` and list rows separate by `8px`–`12px` gaps.

A persistent bottom navigation bar (`Qibla` and `Prayer Times`) anchors both destinations with generous `96px` bottom clearance on main scroll containers so no list item is ever obscured.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 20px
  gutter-2xl: 24px
  section: 32px
  page-margin: 20px
```

## Elevation & Depth

Hierarchy relies on **tonal layering** and **crisp hairline outlines** (`outline-variant` at low opacity) rather than heavy drop shadows. The alabaster canvas (`surface`) sits at the base, elevated cards use `surface-container-lowest` (`#FFFFFF`) or `surface-container-low` (`#F5F3EE`), and the primary hero card (such as the next-prayer countdown) uses `primary-container` (`#144537`) with subtle ambient depth. Glassmorphism and heavy blurs are avoided to preserve crisp, paper-like legibility.

## Shapes

Corners are soft and architectural: `16px` (`lg`) for cards and prayer rows, `24px` (`xl`) for hero countdown cards and bottom navigation docks, and `9999px` (`full`) for circular compass dials, timezone badges, and pill indicators.

```yaml
rounded:
  sm: 6px
  DEFAULT: 10px
  md: 12px
  lg: 16px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Motion is calm, precise, and physical—mirroring a damped magnetic compass needle settling smoothly toward the Kaaba. Tab switches and button presses respond within `120ms`, while compass dial rotations use an ease-out curve with zero bounce. Nothing loops purely for decoration.

```yaml
motion:
  state-change:
    duration: 120ms
    delay: 0ms
    timingFunction: ease-out
  needle-settle:
    duration: 320ms
    delay: 0ms
    timingFunction: cubic-bezier(0.22, 1, 0.36, 1)
  surface-enter:
    duration: 240ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
```

## Voice & Content Strategy

- **Tone of voice:** Calm, respectful, and clear. Copy states facts directly without exclamation marks or filler phrases.
- **Capitalisation:** Title Case for screen titles, prayer names (`Fajr`, `Dhuhr`, `Asr`, `Maghrib`, `Isha`), and navigation tabs; Sentence case for helper labels and location notes.
- **Numbers & time:** Use 24-hour format (`04:32`, `11:54`, `15:14`, `17:58`, `19:10`) or crisp `HH:MM:SS` countdowns with `tabular-nums`, and pair city names with an explicit timezone badge (`WIB`).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **List** → `@components/list.html` — `list-single`, `list-two-line`, `list-leading-icon`, `list-trailing-action`, `list-interactive`, `list-interactive-2`
- **Tabs** → `@components/tabs.html` — `tabs-horizontal`, `tabs-with-icon`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
