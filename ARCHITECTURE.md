# Architecture

## Overview
A fully offline-first, privacy-respecting Islamic companion application built with **Flutter**. The system operates with zero backend servers, zero advertisements, and zero analytics or tracking SDKs.

## Directory Structure (Feature-First Clean Architecture)
The codebase is organized by feature modules alongside a shared core layer:

```text
lib/
├── core/                  # Shared utilities, base classes, theme, routing, and core database setup
└── features/              # Self-contained feature modules (data, domain, presentation)
    ├── home/              # Main dashboard and daily summary
    ├── prayer/            # Prayer times calculation and local notifications
    ├── quran/             # Quran reader, bookmarks, and audio/text data
    ├── hadith/            # Hadith collections and search
    ├── adhkar/            # Daily supplications and counters
    ├── routines/          # Habit and worship tracking
    ├── calendar/          # Hijri/Gregorian calendar and Islamic events
    ├── knowledge/         # Educational articles and guides
    ├── qibla_map/         # Qibla compass and map view
    ├── backup/            # Local/cloud user-owned data backup & restore
    └── settings/          # App preferences and localization
```

## Architectural Rules & Invariants

### Privacy & Infrastructure Constraints
- **Zero Backend:** All business logic, calculations, and data storage happen locally on the device. Do not introduce custom backend APIs or remote databases.
- **Zero Ads:** Never integrate ad networks or monetization SDKs.
- **Zero Tracking:** Never add analytics, crash-reporting, or user-tracking SDKs.

### Layer Boundaries
- **Feature Isolation:** Features inside `lib/features/` must remain self-contained and avoid tight cross-feature coupling. Shared logic belongs in `lib/core/`.
- **Clean Architecture Layers:** Each feature separates **Domain** (entities, repository interfaces, use cases), **Data** (Drift DAOs, local data sources, repository implementations), and **Presentation** (UI widgets and state management). The Domain layer must never depend on Flutter UI or external data packages.

## AI Agent & Development Workflow Rules

### Package & API Verification
- **Verify `pubspec.lock` First:** Always inspect `pubspec.lock` and the installed package source/signatures to confirm exact API versions before writing code—especially for packages with frequent breaking changes:
  - `google_sign_in`
  - `drift`
  - `flutter_local_notifications`
  - `flutter_map`

### Dependency & Code Generation Management
- **No Unnecessary Package Additions:** Never run `flutter pub add` unless strictly necessary for a requested feature that cannot be built with existing dependencies.
- **Manual Code Generation:** Do not run `build_runner` inside automated agent loops. Instruct the user to run the following command manually in their terminal between prompts to save tokens:

  ```bash
  dart run build_runner build -d
  ```