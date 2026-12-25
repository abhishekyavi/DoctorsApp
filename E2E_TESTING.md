# End-to-End Testing Guide

This guide walks you through testing the full flow between the Patient app (`clinicbook`) and the Doctor app (`DoctorsApp`) using local Codespaces with a local Spring Boot backend.

> **Note:** Flutter Web runs inside your local browser. Opening a Codespaces preview URL in **Chrome or Edge** on your laptop lets the browser call `http://localhost:8080` on your laptop directly (no ngrok needed). You only need to allow Codespaces in your local backend's CORS.
>
> **Shortcut:** To test against the deployed dev backend instead, drop the `--dart-define=API_BASE_URL=...` flags below — both apps default to `https://brightsmile-backend-dev-674105999007.asia-south1.run.app` and section 1 can be skipped.

## 1. Local Machine — Allow Codespaces CORS & Start Spring Boot

In your local `brightsmile-backend/src/main/resources/application-local.yml` (gitignored), add `"https://*.app.github.dev"` under `app.cors.allowed-origin-patterns`:

```yaml
app:
  otp:
    fixed-code: "123456"
  cors:
    allowed-origin-patterns:
      - "http://localhost:[*]"
      - "http://127.0.0.1:[*]"
      - "https://*.app.github.dev"
```

Start the backend (`git pull` on `main` first if you haven't):

```bash
./gradlew bootRun --args='--spring.profiles.active=local'
```

**Quick check:** Open `http://localhost:8080/api/clinics/faciomax` in your browser and confirm it returns **FacioMax Dental Clinic**.

## 2. Codespace 1 (`clinicbook`) — Start the Patient App

Pull `dentist-demo` and run the Dr. Sunil (FacioMax) flavor on port `8081`:

```bash
git pull
flutter run -d web-server --web-hostname=0.0.0.0 --web-port=8081 \
  -t lib/main_drsunil.dart \
  --dart-define=API_BASE_URL=http://localhost:8080
```

Open the forwarded port `8081` link in **Chrome or Edge** on your laptop.

## 3. Codespace 2 (`DoctorsApp`) — Start the Doctor App

Pull `main` and run on port `8082`:

```bash
git pull
flutter run -d web-server --web-hostname=0.0.0.0 --web-port=8082 \
  --dart-define=API_BASE_URL=http://localhost:8080 \
  --dart-define=CLINIC_SLUG=faciomax
```

Open the forwarded port `8082` link in a second tab in the same browser.

## 4. Walk Through the End-to-End Flow

### Step 1: Book in `clinicbook` (Tab 1)
- Sign in with any phone (e.g., `+919876500001`) and OTP `123456`
- Book **two** slots
- Both should return `FM-xxxx` codes

### Step 2: Sign In to `DoctorsApp` (Tab 2)
- Enter Dr. Sunil's seeded phone: `+919900000004`
- Enter OTP: `123456`
- Both `FM-xxxx` bookings should appear under **Today** / **Schedule**

### Step 3: Update Statuses in `DoctorsApp`
- **First booking:** Check in → Start visit → Complete
- **Second booking:** Mark no-show

### Step 4: Verify in `clinicbook` (Tab 1)
- Open **My Bookings** (switch back to the tab to trigger foreground refresh, or reload)
- First booking should show **Completed**
- Second booking should show **Missed**

## 5. Dr. Sharma (Two Branches)

Sharma Dental Care (slug `dr-sharma`) has branches in **Ashok Nagar** and **Indiranagar**.

> **Use the deployed dev backend:** leave out `--dart-define=API_BASE_URL=...`. The local demo seed only has the Ashok Nagar branch.

### Doctor app (`DoctorsApp`)

Build the web app and serve it:

```bash
flutter pub get
flutter build web --dart-define=CLINIC_SLUG=dr-sharma
python3 -m http.server 8082 --bind 0.0.0.0 --directory build/web
```

Or, during development, run it without a separate build step:

```bash
flutter run -d web-server --web-hostname=0.0.0.0 --web-port=8082 \
  --dart-define=CLINIC_SLUG=dr-sharma
```

Open the forwarded port `8082` link. Use one of the two options at a time, as both use the same port.

The slug is fixed at build time, so rebuild to switch between `dr-sharma` and `faciomax`.

### Patient app (`clinicbook`)

Branch selection is on `feature/multi-branch-booking`:

```bash
git checkout feature/multi-branch-booking
flutter run -d web-server --web-hostname=0.0.0.0 --web-port=8081 \
  -t lib/main_drsharma.dart
```

### Test both branches

1. In `clinicbook`, book one appointment at Ashok Nagar and one at Indiranagar. Both should return `SD-xxxx` codes.
2. In `DoctorsApp`, sign in as Dr. Rohit Sharma with `+919900000002` and OTP `123456`.
3. Open **Schedule** and select the booked date. Both bookings should show their branch name.
4. Use the **All branches / Ashok Nagar / Indiranagar** chips to filter. The chips appear once the loaded appointments include both branches.

## Tips

- Use **Chrome or Edge** — Safari blocks `http://localhost` requests from `https://*.app.github.dev`
- If Chrome shows a "Local Network Access" prompt, click **Allow**
