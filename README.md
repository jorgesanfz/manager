# Salon Manager

A cross-platform Flutter app for managing a hair salon on **iPhone, iPad, Android phones, and Android tablets** (plus macOS & Web).

Reworked from the original `jorgesanfz/manager` repository with a fresh **Atelier Sage** Light & Dark Material 3 design, reactive Spanish/English localization, SQLite persistence, and dedicated phone and tablet layouts.

## Key Features

- **Adaptive Phone & Tablet Experience**
  - **Tablets (iPad / Android tablets):** Persistent `NavigationRail`, side-by-side **multi-stylist reception day grid**, weekly calendar view, wide-tablet contextual appointment inspector & daily revenue summary, and master-detail split views for Clients and Stylists.
  - **Phones (iPhone / Android phones):** Bottom `NavigationBar`, compact weekly date strip, stylist filter chips, toggleable timeline & chronological list view, and draggable bottom-sheet editors.
- **Agenda & Bookings**
  - Tap any open 30-minute time slot to book directly for that time and stylist.
  - Attach multiple salon **Services** to an appointment with automatic duration & price calculation.
  - Stylist overlap conflict warnings and one-tap status progression (`Scheduled` → `Confirmed` → `In Progress` → `Completed`).
- **Clients Directory**
  - Live search by name, phone, or hair notes.
  - Hair notes / color formula card, visit count, total spent, and full appointment history.
- **Stylists (Team)**
  - Stylist profiles with role/specialty, calendar accent colors, active status, daily counts, and personal schedules.
- **Catalog (Services & Products)**
  - Categorized salon services (Cut, Color, Styling, Treatments, Beard) and retail products with live `-` / `+` stock steppers and low-stock badges.
- **Settings & Localization**
  - Reactive **Español / English** switcher, **Light / Dark / System** themes, customizable salon name & opening hours, and demo data reset/clear tools.

## Getting Started

```bash
flutter pub get
flutter test
flutter run
```

- **Android:** `flutter run -d android` or `flutter build apk`
- **iOS (iPhone & iPad):** Open on macOS with full Xcode + CocoaPods installed and run `flutter run -d ios`
- **Web preview:** `flutter run -d chrome`
