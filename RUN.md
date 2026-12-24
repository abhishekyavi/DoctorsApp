# Run the Doctor Practice app

## Against the deployed dev backend (default)

The app points to the Cloud Run dev backend by default:

```
https://brightsmile-backend-dev-674105999007.asia-south1.run.app
```

Works on web, desktop, physical devices and the Android emulator with no extra setup:

```bash
flutter run --dart-define=CLINIC_SLUG=faciomax
```

Default `API_BASE_URL` is the Cloud Run URL above and default `CLINIC_SLUG` is `faciomax`.

## Against a local backend

Start `brightsmile-backend` on `http://localhost:8080` with the `local` profile (dev OTP `123456`), then override `API_BASE_URL`.

### Web / desktop / physical Android device (with `adb reverse`)

For a USB-connected Android device, forward port 8080 first:

```bash
adb reverse tcp:8080 tcp:8080
```

Then run:

```bash
flutter run \
  --dart-define=API_BASE_URL=http://localhost:8080 \
  --dart-define=CLINIC_SLUG=faciomax
```

### Android emulator

On the Android emulator, `localhost` points to the emulator itself, so pass `10.0.2.2`:

```bash
flutter run \
  --dart-define=API_BASE_URL=http://10.0.2.2:8080 \
  --dart-define=CLINIC_SLUG=faciomax
```

### Web server

```bash
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 34381 \
  --dart-define=API_BASE_URL=http://localhost:8080 \
  --dart-define=CLINIC_SLUG=faciomax
```

## Demo mode (offline, no backend)

```bash
flutter run --dart-define=USE_DEMO_DATA=true
```

## Flutter terminal commands

- `r` — hot reload
- `R` — hot restart
- `q` — stop the application
