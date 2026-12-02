# Dalti — MVP (Flutter)

Dalti digitises physical waiting lines ("la chaîne") in Algeria. Citizens book a numbered ticket remotely at clinics, post offices, barbershops and restaurants, follow the line live and get an alert when their turn ("Dalti") is near. Managers control the line from a dashboard.

**Version 1.1:** the app is connected to a real **Supabase** database (PostgreSQL + Realtime). It's pre-filled with the same dummy data. **Client preferences** (dark/light mode, language, alert threshold, SMS backup, demo mode) are **stored locally on the phone** with `shared_preferences`. If the server can't be reached, the app keeps working offline on built-in dummy data.

The UI follows the team's Figma design ("Refine Dalti Product Design"): navy and blue palette, eyebrow labels, navy active-ticket card, numbered service list, confirmation step, live queue view, Alerts tab and a provider dashboard with metric cards.

---

## 1. Run it (10 minutes)

Requirements: **Flutter 3.27 or newer** (3.35+ recommended; `flutter --version`), Android Studio or VS Code, and an Android emulator or phone with internet.

```bash
cd dalti
# Generate the android/ and ios/ platform folders (your lib/ and test/ are kept)
flutter create . --project-name dalti --org dz.dalti --platforms=android,ios
flutter pub get
flutter run
```

**Android release builds (APK):** add the internet permission to `android/app/src/main/AndroidManifest.xml`, just above `<application`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

(Debug runs with `flutter run` already have it.)

Run the tests:

```bash
flutter test
flutter analyze
```

> Demo login: any Algerian mobile number. The SMS code is **123456**.
> Use **0555 12 34 56** + "Se connecter" to open the demo account **Amine Meziane**, which already has a booking history in the database.

---

## 2. Demo script (what to show the teacher)

**Client flow**
1. Welcome → **Créer un compte** → name + phone → SMS code `123456`.
2. Pick **Client / Citoyen**.
3. Home: search, wilaya filter, category chips, live wait per place.
4. Open **Algérie Poste — Hydra** → choose **Retrait CCP** → **Obtenir mon ticket**.
5. Live tracker: now serving, position, estimated time, progress, QR code. The line moves by itself. An in-app alert appears when 3 people are left ("Dalti approche !"), then "C'est Dalti !" when called.
6. **Mon ticket** tab → History → **Noter** a past visit (rating + comment).
7. Clinic → **Rendez-vous** mode → pick a day and slot. Fridays are skipped because it's the weekend.
8. Profile: switch language **FR / ع / EN**. Arabic flips the whole UI right-to-left.

**Provider flow** (Profile → *Changer de rôle* → *Gérant d'établissement*)
1. Choose an establishment.
2. **File** tab: Call next / Mark served, Skip, Pause / Resume, Close / Open, + Client (walk-in).
3. **Scanner** tab: verify a ticket by code or simulated QR scan, which blocks fake tickets.
4. **Stats** tab: served, waiting, no-show rate, share of clients using Dalti, crowd curve.
5. **Réglages**: the establishment's entrance QR poster (clients scan it to join).

Tip: book a ticket at the establishment you manage as a client first, then switch role and call it. The client ticket updates live.

---

## 3. Screenshots to submit (checklist)

| # | Screen | File |
|---|--------|------|
| 1 | Welcome | `screens/auth/welcome_screen.dart` |
| 2 | Sign up (phone +213) | `screens/auth/login_screen.dart` |
| 3 | SMS code (6 digits) | `screens/auth/otp_screen.dart` |
| 4 | Role selection | `screens/auth/role_screen.dart` |
| 5 | Home + active ticket card | `screens/client/home_screen.dart` |
| 6 | Wilaya filter sheet | `screens/client/home_screen.dart` |
| 7 | Scan establishment QR | `screens/client/scan_join_screen.dart` |
| 8 | Establishment details | `screens/client/establishment_screen.dart` |
| 9 | Confirm ticket / appointment | `screens/client/confirm_screen.dart` |
| 10 | Live queue tracker + QR | `screens/client/ticket_screen.dart` |
| 11 | "Dalti approche !" alert | `core/app_state.dart` |
| 12 | My tickets + history + rating | `screens/client/tickets_screen.dart` |
| 13 | Alerts (notifications) | `screens/client/notifications_screen.dart` |
| 14 | Profile / settings | `screens/client/profile_screen.dart` |
| 15 | Same screen in Arabic (RTL) | — |
| 16 | Provider dashboard | `screens/provider/dashboard_screen.dart` |
| 17 | Arrival check-in (QR / code) | `screens/provider/scan_checkin_screen.dart` |
| 18 | Provider stats | `screens/provider/stats_screen.dart` |
| 19 | Provider settings + entrance QR | `screens/provider/provider_settings_screen.dart` |

Take screenshots with the emulator's camera button, or run `flutter screenshot` while the app is running.

---

## 4. Project structure

```
lib/
├── main.dart                  entry point (loads prefs, connects Supabase)
├── app.dart                   MaterialApp, theme, FR/AR/EN locales, root routing
├── core/
│   ├── app_state.dart         state (ChangeNotifier): Supabase or offline, alerts, demo
│   ├── prefs.dart             local preferences (shared_preferences)
│   ├── config.dart            Supabase URL + publishable key
│   ├── strings.dart           translations FR / AR / EN (300 keys)
│   └── theme.dart             design tokens from the Figma design
├── data/
│   ├── models.dart            Establishment, ServiceType, QueueState, Ticket…
│   ├── dummy_data.dart        offline dummy data (same as the database seed)
│   └── remote.dart            Supabase data layer (queries, RPC, realtime)
├── widgets/common.dart        reusable components (cards, pills, metric cards…)
└── screens/
    ├── auth/                  welcome, sign-up/login, OTP, role
    ├── client/                home, details, confirm, ticket, tickets, alerts, profile, scan
    └── provider/              dashboard, check-in scanner, stats, settings
test/widget_test.dart          logic, preferences and widget tests
supabase/migrations/           database schema, functions, dummy data (SQL)
```

**Architecture:** one `AppState` (ChangeNotifier) exposed through an `InheritedNotifier` (`AppScope`). Screens read it with `AppScope.of(context)` and rebuild when it changes. Packages: `supabase_flutter` (database + realtime), `shared_preferences` (local preferences) and `qr_flutter` (QR codes).

**Feature → code mapping (requirements)**

| Requirement | Where |
|---|---|
| Authentication + role selection | `auth/*`, `AppState.login/chooseRole` |
| Search & filter by category and wilaya | `client/home_screen.dart` |
| Remote ticket + appointment booking | `client/confirm_screen.dart`, `AppState.bookTicket/bookAppointment` |
| Real-time tracker (now serving, people ahead, ETA) | `client/ticket_screen.dart`, `AppState.peopleAhead/ticketWaitMinutes` |
| Alerts when the turn approaches | `AppState._checkAlerts/_notify`, Alerts tab |
| Provider dashboard (Call next, Skip, Pause/Close, Walk-in) | `provider/dashboard_screen.dart`, `AppState.callNext/setQueueStatus/addWalkIn` |
| QR check-in against fake tickets | ticket QR in `ticket_screen.dart`, `provider/scan_checkin_screen.dart`, `AppState.checkIn` |
| Booking history + ratings/reviews | `client/tickets_screen.dart`, `AppState.rateTicket` |

## 5. Database (Supabase)

Project **Dalti** (`rkmuxnkihqkpdfsxmhbj`, region eu-west-1). The SQL is in `supabase/migrations/`:

| File | Content |
|---|---|
| `…_dalti_schema.sql` | enums, 7 tables, indexes, Row Level Security, Realtime |
| `…_dalti_functions.sql` | the API: SQL functions called by the app (RPC) |
| `…_dalti_seed_dummy_data.sql` | dummy data: 12 wilayas, 12 places, 36 services/lines, ~330 tickets, 36 reviews, demo account |

```mermaid
erDiagram
  wilayas ||--o{ establishments : "located in"
  establishments ||--o{ services : offers
  services ||--|| queues : "live line"
  services ||--o{ tickets : "issued for"
  profiles ||--o{ tickets : books
  establishments ||--o{ reviews : receives
  profiles ||--o{ reviews : writes
  tickets ||--o| reviews : "rated by"
```

- **wilayas**: code, name (FR/AR)
- **establishments**: name, category (clinic/post/barber/restaurant), wilaya, address, accepts appointments, `join_code` (entrance QR)
- **services**: one counter/guichet (code, ticket letter, labels FR/AR/EN, average minutes)
- **queues**: live state of each line (open/paused/closed, now serving, last number, served/skipped today)
- **profiles**: phone (+213), full name, role, managed establishment
- **tickets**: one person in a line (online, appointment or walk-in): number, code, status (waiting → called → served/skipped/cancelled), priority, checked-in
- **reviews**: rating 1–5 + comment, one per served ticket

**How the app uses it**
- **Reads:** public tables (RLS: read-only; `profiles` is not readable, so phone numbers stay private).
- **Writes:** only through SQL functions (`book_ticket`, `book_appointment`, `cancel_ticket`, `call_next`, `set_queue_status`, `add_walk_in`, `check_in`, `rate_ticket`, `upsert_profile`, `set_profile_role`). They run as one transaction on the server and lock the line, so two phones never get the same number. Direct inserts and updates are refused by RLS.
- **Realtime:** the app listens to `queues` and `tickets`. When a manager presses "Call next" on one phone, the client's tracker updates on the other phone within about a second.
- Code: `lib/data/remote.dart` (Supabase layer) and `lib/core/app_state.dart` (state, offline fallback). Keys are in `lib/core/config.dart`: the publishable key only, never the database password.

**Security (MVP vs production):** the SMS code is checked in the app (demo code), and the functions accept any profile id. That's fine for a class demo, and Supabase's security advisor flags it as a warning. For production: enable **Supabase Auth with phone OTP** (needs an SMS provider such as Twilio), use `auth.uid()` in the functions instead of `p_profile_id`, and restrict manager functions to the establishment's manager.

## 6. Local preferences (on the phone)

Stored with `shared_preferences` (`lib/core/prefs.dart`), **not** in the database:

| Preference | Where to change it |
|---|---|
| Appearance: System / Light / **Dark** (dark palette from the Figma design) | Profil → Apparence |
| Language FR / AR / EN | Profil, or the welcome screen |
| Alert threshold (people left) | Profil |
| SMS backup alert | Profil |
| Demo mode (simulated movement) | Profil |
| Session (name, phone, role) so the app stays signed in | automatic |

Preferences survive logout and app restarts. A unit test checks this (`test/widget_test.dart`).

## 7. Next steps

- Supabase Auth with real SMS OTP, plus push notifications (Firebase Cloud Messaging or OneSignal).
- Real camera scanning (`mobile_scanner`).
- Nightly reset of the "served today" counters (pg_cron).
- Inter / IBM Plex Sans Arabic fonts from the Figma design.
