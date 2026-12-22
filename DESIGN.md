---
name: "Istiqamati Design System"
description: "Contemporary Islamic Minimalism for Istiqamati — a serene, local-first Flutter Material 3 Islamic companion app in Warm Alabaster light mode and Deep Obsidian dark mode."
---

## Overview

Istiqamati is a free, ad-free, local-first Islamic companion app built on Flutter Material 3 principles. Its visual identity embodies **Contemporary Islamic Minimalism**: calm, unhurried, and distraction-free, with generous breathing room, crisp typographic hierarchy, and zero visual clutter.

- **Brand Personality:** Serene, grounded, trustworthy, and reverent without heaviness.
- **Audience:** Practicing Muslims seeking a quiet daily anchor for prayer times, Adhkar, Quranic reflection, and spiritual consistency (*Istiqama*) without ads, trackers, or noise.
- **Aesthetic Direction:** Warm Alabaster (`#F7F5F0`) and Pure Soft White (`#FFFFFF`) in Light Mode; Deep Obsidian (`#0A100E`) and Elevated Pine Slate (`#121D19`) in Dark Mode. Subtle 3% opacity geometric *mashrabiya* latticework appears strictly inside hero headers—never as page-wide wallpaper.

## Colors

The color system pairs deep botanical emerald with muted antique gold against warm architectural neutrals. Light mode feels like sunlit limestone and soft parchment; dark mode feels like quiet night prayer in a dimly lit sanctuary.

- **Deep Emerald (`#0F4C3A`) & Luminous Emerald (`#2CA58D`):** Primary brand anchors representing stillness, growth, and focus.
- **Muted Antique Gold (`#C5A059`) & Warm Gold (`#D4B475`):** Secondary accents reserved for sacred timestamps, active highlights, and progress arcs.
- **Hairline Borders & Tonal Surfaces:** Surfaces separate via subtle tonal steps and `1px` hairline borders rather than drop shadows.

```yaml
colors:
  deep-emerald: "#0F4C3A"
  deep-emerald-end: "#082D22"
  antique-gold: "#C5A059"
  luminous-emerald: "#2CA58D"
  warm-gold: "#D4B475"
  warm-alabaster: "#F7F5F0"
  deep-obsidian: "#0A100E"
  pine-slate: "#121D19"
  on-hero: "#FFFFFF"
  on-hero-muted: "#CBE5DC"
  light:
    background: "#F7F5F0"
    surface: "#FFFFFF"
    surface-container: "#F1EFE9"
    reading-paper: "#FAF8F2"
    primary: "#0F4C3A"
    on-primary: "#FFFFFF"
    primary-container: "#E2EFEA"
    on-primary-container: "#002117"
    secondary: "#C5A059"
    on-secondary: "#261900"
    on-surface: "#1A211E"
    on-surface-variant: "#606D67"
    outline: "#8B928E"
    outline-variant: "#E4E0D8"
  dark:
    background: "#0A100E"
    surface: "#121D19"
    surface-container: "#172520"
    reading-paper: "#0C1310"
    primary: "#2CA58D"
    on-primary: "#00201A"
    primary-container: "#0D352B"
    on-primary-container: "#87F6DB"
    secondary: "#D4B475"
    on-secondary: "#261900"
    on-surface: "#EDF2EF"
    on-surface-variant: "#9AA8A2"
    outline: "#717975"
    outline-variant: "#1E2E28"
```

## Typography

Three Google Fonts carry distinct roles across Latin UI, Arabic UI, and Quranic scripture:

- **Plus Jakarta Sans** (`headline`, `title`, `body`, `label`): Clean geometric sans-serif for navigation, prayer labels, and translations, with `tabular-nums` on all countdowns and prayer times.
- **IBM Plex Sans Arabic** (`arabic-ui`): Crisp, legible modern Arabic sans-serif for Arabic UI labels, Adhkar titles, and bilingual chips.
- **Amiri Quran** (`quran`): Classical Uthmanic calligraphy reserved exclusively for Quranic verses and sacred excerpts, rendered with generous line height (`2.0`) for diacritical clarity.

```yaml
typography:
  display-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 32px
    fontWeight: 600
    lineHeight: 38px
    letterSpacing: -0.5px
  headline-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 22px
    fontWeight: 600
    lineHeight: 28px
    letterSpacing: -0.25px
  title-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: -0.1px
  title-sm:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0px
  body-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 21px
    letterSpacing: 0px
  body-sm:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 18px
    letterSpacing: 0.1px
  label-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 13px
    fontWeight: 600
    lineHeight: 18px
    letterSpacing: 0.1px
  label-sm:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 14px
    letterSpacing: 0.2px
  arabic-ui-md:
    fontFamily: "IBM Plex Sans Arabic"
    fontSize: 14px
    fontWeight: 500
    lineHeight: 22px
    letterSpacing: 0px
  quran-lg:
    fontFamily: "Amiri Quran"
    fontSize: 24px
    fontWeight: 400
    lineHeight: 46px
    letterSpacing: 0px
```

## Layout & Spacing

A mobile-first single-column layout (`390px` reference width) with generous `20px` outer horizontal margins and `16px` vertical rhythm between cards. Built on a strict `4px` base grid (`4px`, `8px`, `12px`, `16px`, `20px`, `24px`, `32px`) so every card padding, chip gap, and section spacing aligns cleanly.

```yaml
spacing:
  xs: 4px
  sm: 8px
  md: 12px
  lg: 16px
  xl: 20px
  2xl: 24px
  3xl: 32px
```

## Elevation & Depth

Istiqamati rejects heavy drop shadows and visual noise. Hierarchy is established through:
- **Tonal surface stepping:** Warm Alabaster (`#F7F5F0`) or Deep Obsidian (`#0A100E`) canvas beneath Pure Soft White (`#FFFFFF`) or Elevated Pine Slate (`#121D19`) cards.
- **1px hairline borders:** `outline-variant` borders frame every card, prayer row, and interactive chip cleanly.
- **Hero focal contrast:** Only the Next Prayer hero card uses a rich Deep Emerald gradient with a 3% opacity geometric *mashrabiya* SVG lattice overlay.

## Shapes

Soft, architectural curvature consistent with Flutter Material 3:
- **Cards (`20px`):** All dashboard cards (Hero Prayer card, Prayer Strip container, Daily Istiqama card, Verse of the Day card).
- **Buttons & Chips (`14px`):** Interactive action buttons, checkable routine chips, and location pills (or `9999px` for compact status pills).

```yaml
rounded:
  sm: 8px
  DEFAULT: 14px
  md: 14px
  lg: 20px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Motion is unhurried and tactile, honoring `prefers-reduced-motion`. Interactive toggles (notification bells, Istiqama routine chips, bottom tab switches) respond within `150ms` using `transform` and `opacity` only. Progress rings and countdown arcs transition smoothly without layout shifts.

```yaml
motion:
  state-change:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-enter:
    duration: 240ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
```

## Voice & Content Strategy

- **Tone:** Calm, clear, respectful, and concise. Never preachy, gamified, or cluttered with promotional copy.
- **Capitalisation:** Title Case for prayer names, routine names, and navigation tabs; Sentence case for secondary descriptions and translations.
- **Numbers & Dates:** Always use `tabular-nums` for prayer times (`17:42`), live countdowns (`01:24:18`), and completion ratios (`4/6`). Hijri and Gregorian dates sit side by side separated by a middle dot (`14 Ramadan 1448 • 21 Dec 2026`).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html` — `chip-action`, `chip-input`, `chip-with-icon`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
