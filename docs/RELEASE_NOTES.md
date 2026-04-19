# Release notes

## 1.0.0 (build 5) — 2026-04-14

Incremental update on top of the first Play release.

### What’s new

- **Dashboard:** Weekly presence summary and refreshed place cards (clearer status and layout polish).
- **History / calendar:** Streak tracking and visual improvements so patterns are easier to see at a glance.
- **Arrival greetings:** When you enter a saved place’s area, the app can show a short in-app greeting (geofence-based).
- **Reliability:** Ongoing fixes and internal groundwork for subscriptions and feature access.

---

## 1.0.0 — First release (2025-02-24)

**I Was There** is an Android app that tracks your presence at chosen places. A background job runs on a schedule, checks your location against saved places (within a radius), and marks each day as **present** or **not present**. You can optionally sync that history one-way to Google Calendar.

**Target:** Android 12+ (API 31). Built with Flutter.

---

### Features

- **Places**
  - Add, edit, and delete places (home, office, gym, etc.) with name, address, and radius.
  - Map view with OpenStreetMap (no API key required); set or adjust location by moving the map or using “My location.”
  - Dashboard showing your places and today’s presence status.

- **Calendar**
  - History view with a calendar grid: see which days you were present at each place.
  - Filter by place; tap a day for details.
  - Manual attendance: mark a day as present or not present for any place.

- **Background location**
  - Periodic background checks (configurable interval) to detect when you’re within a place’s radius and record presence for the day.
  - First-run onboarding walks you through location permissions (foreground and background).

- **Settings**
  - Optional **Google Calendar sync**: one-way sync of “I was there” events to a Google Calendar.
  - Sign in with Google; toggle sync on/off; “Sync now” to push current data.
  - Sync details and connected account info in Settings.

- **Onboarding**
  - Guided flow for location permissions and a short completion step before entering the main app.

---

### Technical

- **Stack:** Flutter (Dart), Bloc, go_router, GetIt + Injectable, Drift + SQLite, Workmanager, Geolocator, flutter_map (OSM), Google Sign-In & Google APIs for Calendar.
- **Release build:** Signed AAB for Play Store; see [BUILD_SIGNED_AAB.md](BUILD_SIGNED_AAB.md) for instructions.

---

### Notes

- This is the first public release. We’d love your feedback and bug reports.
- Calendar sync is one-way only (app → Google Calendar); events are created/updated by the app.
