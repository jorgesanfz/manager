# Salon Manager · KINETIC MONO

A cross-platform Flutter hair salon management app for **iPhone, iPad, Android phones, and Android tablets** (plus macOS & Web).

Designed with the **KINETIC MONO · Mineral Petrol** visual system — inspired by Swiss timetable precision and tactile hardware instruments (Braun / Teenage Engineering), with a restrained 3-tone Light & Dark Mineral Petrol palette.

## Key Features

- **Tablet Experience (iPad / Android Tablet — Reception Console)**
  - **Swiss Telemetry Top Bar:** Live ticking digital clock, `LIVE` date signal badge, 1-tap `NEXT FREE` slot jump, indexed section tabs (`01 AGENDA`–`05 AJUSTES`), daily revenue checkout trigger, and instant Light/Dark switch.
  - **62/38 Bento Agenda:** High-contrast **Schedule Matrix** (with stark inverted `NOW` active block + automatic dashed **Open Slot** free-gap detection), Multi-Stylist **Columns Grid**, and **Week View** on the left — paired with an always-on **3-Tap Quick-Pad** (or contextual Appointment Inspector) on the right.
  - **Master-Detail Directories:** Split-screen Clients (with hair notes / color formulas & visit history) and Stylists (with personal schedules).
- **Phone Experience (iPhone / Android Phone — One-Thumb Instrument)**
  - **Giant Clock & Telemetry Header** with compact weekly strip and stylist filter keys.
  - **Inverted `NOW` Hero Card** surfacing the active client's hair formula and 1-tap status progression.
  - **Pinned Thumb-Zone Action Deck:** Direct **`+ QUICK BOOK`** (3-tap Quick-Pad) and **`CHECKOUT`** hardware keys right above the indexed mono footer (`01 NOW`–`05 SET`).
- **Complete Salon Operations**
  - Multi-service booking with automatic duration & price totals, stylist conflict detection, status lifecycle, retail product inventory with live `-`/`+` stock steppers and low-stock alerts, reactive **ES / EN** localization, and local SQLite persistence.

## Run & Build

```bash
flutter pub get
flutter test
flutter run -d chrome      # Instant preview (resize window for phone & tablet layouts)
flutter run -d android     # Android phone or tablet
flutter run -d ios         # iPhone or iPad (requires Xcode + CocoaPods on macOS)
```
