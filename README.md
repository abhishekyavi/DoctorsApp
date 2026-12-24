# BrightSmile Practice (doctor demo)

A Flutter companion app for **Dr. Ananya Kulkarni** of the fictional
**BrightSmile Dental Care**. She opens it on her phone between patients to see
who is coming today and this week, each patient's visits, treatments and
payments, and whether they are new or returning.

**Demo only:** all 28 patients, appointments and payments are made up and
generated on the device. There is no backend, nothing is saved, and
*More → Reset demo data* restores the starting state.

> Branch `dentist-doctor-app` is dedicated to this app and is never merged
> into `main` or `dentist-demo`.

## How it differs from the patient app

| | Patient app (`dentist-demo`) | Doctor app (this branch) |
|---|---|---|
| User | A patient | Dr. Ananya |
| Starts with | Create account | 4-digit PIN (any PIN, or *Use demo PIN*) |
| Main job | Browse services and book a visit | Track the day, the week, patients and payments |
| Data | The patient's own bookings | 28 patients, ~6 months of history, 2 weeks ahead |
| Look | Light, calm blue | Navy-to-blue gradients, glass cards, charts, light and dark mode |

## Screens

| Light | Dark |
|---|---|
| ![Today](docs/screenshots/03_today_light.png) | ![Today](docs/screenshots/03_today_dark.png) |

1. **Splash and sign in** — animated tooth logo, the doctor's avatar, a PIN
   keypad, *Use demo PIN* and a 1-second loading state.
2. **Today** — greeting and date, a frosted *Next patient* card with a live
   countdown, New/Returning badge and medical alerts, KPI cards (appointments
   with a progress ring, new vs returning, collected today, pending dues) and
   a timeline of the day with a *now* line. Swipe a row right to check in or
   left to mark a no-show.
3. **Schedule** — Day/Week toggle and a week strip with the booking count per
   day (Sundays closed). Day view lists every Morning/Afternoon/Evening slot
   as booked or free (tap a free slot to book it). Week view groups
   appointments by day with totals.
4. **Patients** — search by name or phone, filter chips (All, Active today,
   New, Returning, In treatment, Payment due), sort by next visit, last visit
   or name. Cards show age, gender, last and next visit, visit count and tags.
5. **Patient profile** — gradient header with a Hero avatar, masked phone,
   *Patient since*, stat pills and Call / WhatsApp / Add note (demo
   SnackBars). Tabs: **Overview** (alerts, treatment plan progress, next
   appointment), **Visits** (re-visit timeline), **Services** (each service,
   how often, last date) and **Payments** (invoices, method, status, totals).
6. **Appointment** — patient summary, service, time, duration, chair, visit
   type, concern and the last 3 visits. *Check in → Start visit → Complete
   visit*, or *Mark no-show*. Completing opens **Record payment** (amount
   pre-filled, UPI / Card / Cash / Insurance).
7. **Payments** — collected today, this week and this month, an animated
   7-day bar chart, a payment-method donut, outstanding dues (tap to open the
   patient) and recent transactions.
8. **More** — doctor profile, System/Light/Dark theme, clinic hours and
   address, *About this demo*, *Reset demo data* and *Sign out*.
9. **New appointment** (the floating **+**) — pick a patient, service, day
   and free slot.

All screenshots (390×844, light and dark) are in
[`docs/screenshots/`](docs/screenshots/).

## 1-minute demo script

1. Tap **Use demo PIN**.
2. On **Today**, point out the *Next patient* card and the timeline; tap the
   **Next patient** card.
3. Tap **Check in**, **Start visit**, then **Complete visit**.
4. Choose **Card** and tap **Record ₹500**; go back — *done* count and
   *collected today* have updated.
5. Tap **Schedule**, then **Week** to see the whole week.
6. Tap **Patients**, filter **Payment due**, and open a patient; look at the
   **Visits** and **Payments** tabs.
7. Tap **Payments** for the revenue chart and dues.
8. Tap **More → Dark** to show dark mode.

## Install on an Android phone

Use the release APK attached to the session, or build it yourself:

```bash
flutter build apk --release
# build/app/outputs/flutter-apk/app-release.apk
```

1. Copy `app-release.apk` to the phone (USB, Google Drive or email).
2. Open it from the Files app. If asked, allow *Install unknown apps* for the
   app you opened it from.
3. Tap **Install**, then open **BrightSmile Practice** from the home screen.

The APK is signed with the debug key, which is fine for a demo but not for the
Play Store. With a phone connected over USB you can also run
`flutter install --release`.

**As a web app:** `flutter build web`, host `build/web`, open it on the phone
and use *Add to Home screen*. `web/manifest.json` gives it its name, icon and
navy theme.

## Run and test

Requires Flutter 3.47 or newer (the app imports `package:material_ui`).

### Against the deployed dev backend (default)

The app defaults to the Cloud Run dev backend
(`https://brightsmile-backend-dev-674105999007.asia-south1.run.app`), so this
works on every platform with no port forwarding:

```bash
flutter run --dart-define=CLINIC_SLUG=faciomax
```

### Against a local backend

Start `brightsmile-backend` on `http://localhost:8080` (`local` profile, dev OTP `123456`)
and override `API_BASE_URL`.

- **USB-connected Android device:** forward port 8080 first:
  ```bash
  adb reverse tcp:8080 tcp:8080
  flutter run \
    --dart-define=API_BASE_URL=http://localhost:8080 \
    --dart-define=CLINIC_SLUG=faciomax
  ```
- **Android emulator:**
  ```bash
  flutter run \
    --dart-define=API_BASE_URL=http://10.0.2.2:8080 \
    --dart-define=CLINIC_SLUG=faciomax
  ```
- **Demo mode (offline, no backend):**
  ```bash
  flutter run --dart-define=USE_DEMO_DATA=true
  ```

### Checks and builds

```bash
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --dart-define=CLINIC_SLUG=faciomax
flutter build web
flutter build apk --release
```

Regenerate screenshots and icons:

```bash
flutter test --dart-define=SCREENSHOTS=true test/screenshots_test.dart
python3 tool/generate_icons.py   # needs Pillow
```

## Project structure

- `lib/main.dart` — `PracticeApp`; owns the in-memory `PracticeStore`, theme
  mode and the phone-width frame on wide screens
- `lib/data/demo_data.dart` — practice, dentist, services, 28 patients,
  treatment plans and today's appointments
- `lib/data/demo_generator.dart` — deterministic history, future bookings,
  invoices and payments relative to the (injectable) clock
- `lib/state/practice_store.dart` — queries (dashboard, schedule, patients,
  payments) and actions (check in, complete, record payment, book)
- `lib/models/` — `Patient`, `Appointment`, `DentalService`, `Invoice`,
  `Payment`, `TreatmentPlan`
- `lib/screens/` — one file per screen and bottom sheet
- `lib/widgets/` — glass cards, pills, avatars, timeline, KPI cards,
  `CustomPainter` charts (bar, donut, ring, sparkline), motion helpers and the
  floating navigation bar
- `lib/theme/app_theme.dart` — palette, spacing and light/dark themes
- `android/`, `web/` — app label, portrait lock, launcher icons, splash and
  PWA manifest
- `test/widget_test.dart` — widget tests with a fixed clock
