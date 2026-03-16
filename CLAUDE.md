# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

---

# CLAUDE.md

Ce fichier fournit des indications à Claude Code (claude.ai/code) pour travailler dans ce dépôt.

---

## Project / Projet

Flutter app generating QR codes from business card contact info. Data is encoded locally as JSON — no server involved.

Application Flutter générant des QR codes à partir d'informations de carte de visite. Les données sont encodées localement en JSON — aucun serveur impliqué.

---

## Commands / Commandes

```bash
# Install dependencies / Installer les dépendances
flutter pub get

# Run in debug / Lancer en debug
flutter run

# Run tests / Lancer les tests
flutter test

# Run a single test file / Lancer un seul fichier de test
flutter test test/widget_test.dart

# Build Android APK
flutter build apk

# Build for web
flutter build web

# Analyze code / Analyser le code
flutter analyze
```

---

## Architecture

```
lib/
├── main.dart            # Entry point, theme setup, portrait lock, localization
├── models/
│   └── contact_model.dart   # Contact data class, JSON serialization, validation
├── screens/
│   ├── home_page.dart       # Form (8 fields + date picker), AboutPage dialog
│   └── qr_view_page.dart    # QR display, save/share/email actions
├── theme/
│   └── theme_dart.dart      # Material Design 3 light/dark themes
└── utils/
    └── validators.dart      # Email, phone, required field validators
```

**Data flow / Flux de données:**
1. `HomePage` collects contact info via form
2. On submit, creates a `Contact` object and navigates to `QRViewPage`
3. `QRViewPage` encodes contact as JSON → renders QR via `qr_flutter`
4. User can save (to Documents), share (via `share_plus`), or email (via `url_launcher`)

**State management:** StatefulWidget + TextEditingControllers + `setState()` — no external state library.

---

## Key Behaviors / Comportements importants

- **Orientation:** Portrait only (locked in `main.dart`)
- **Localization:** French primary, English secondary (`flutter_localizations` + `intl`)
- **Sensitive data masking:** Phone and email are partially masked in the QR view display
- **Storage permissions:** Requested at runtime via `permission_handler` before saving QR image
- **QR save path:** Documents directory (Android 10+), obtained via `path_provider`
- **No `image_gallery_saver`:** Was removed; saving uses `RepaintBoundary` + file write

---

## Key Dependencies / Dépendances clés

| Package | Usage |
|---|---|
| `qr_flutter` | QR code rendering |
| `share_plus` | Share sheet |
| `url_launcher` | Open email/mailto URI |
| `path_provider` | File system paths for saving |
| `permission_handler` | Runtime storage permissions |
| `intl` | Date formatting, i18n |
