# Codespace and Application Setup

This guide restores the application after leaving and reopening this Codespace.

## Initial Setup - Flutter Installation (First Time Only)

If Flutter is not yet installed in your Codespace, follow these steps:

### Step 1: Clone Flutter SDK

```bash
git clone https://github.com/flutter/flutter.git ~/flutter
```

This will download the Flutter SDK to your home directory. This may take a few minutes.

### Step 2: Add Flutter to PATH

```bash
export PATH="$PATH:$HOME/flutter/bin"
echo 'export PATH="$PATH:$HOME/flutter/bin"' >> ~/.bashrc
source ~/.bashrc
```

This makes the `flutter` command available in your terminal.

### Step 3: Verify Flutter Installation

```bash
flutter doctor
```

You should see output showing Flutter version and available devices.

### Step 4: Navigate to Project and Install Dependencies

```bash
cd /workspaces/Flutter
flutter pub get
```

## Before leaving the Codespace

Save and commit any source changes:

```bash
git status
git add .
git commit -m "Update application"
git push
```

The running application stops when the Codespace or terminal session stops. Press `q` in the Flutter terminal to stop it cleanly.

## When opening a new Codespace (Flutter Already Installed)

If you've already completed the Flutter installation steps above, follow these steps:

Open the repository in GitHub Codespaces, wait for the environment to finish setting up, and open the project terminal.

Change to the project directory if needed:

```bash
cd /workspaces/Flutter
```

Ensure Flutter is in your PATH:

```bash
export PATH="$PATH:$HOME/flutter/bin"
```

Get the latest committed changes:

```bash
git pull
```

Install the project dependencies:

```bash
flutter pub get
```

Start the application:

```bash
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 34381
```

Wait until the terminal shows the application is being served. Open:

http://localhost:34381

## Returning to an existing stopped Codespace

Start the Codespace again, open the project folder, then run:

```bash
export PATH="$PATH:$HOME/flutter/bin"
cd /workspaces/Flutter
git pull
flutter pub get
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 34381
```

## Return to the same code state

The repository can only restore committed changes. Pull normally after returning:

```bash
git pull
```

If work was committed locally but not pushed, push it before leaving :

```bash
git push
```

Uncommitted files are not available in a newly created Codespace unless they are saved and committed to Git.

## Viewing the Application in Mobile Screen Size

Once the application is running, you can view it in mobile screen size to test responsive design.

### Option 1: View in VS Code (Built-in Browser)

1. Press `Ctrl + Shift + P` (or `Cmd + Shift + P` on Mac)
2. Type: `Simple Browser: Show`
3. Paste the application URL (displayed in terminal or use: `http://localhost:34381`)
4. Press Enter
5. The app will open in VS Code's built-in browser

Then use Chrome DevTools (see Option 2) to toggle mobile view.

### Option 2: View in External Browser with Mobile Preview

1. Open the application URL in your browser:
   - Local: `http://localhost:34381`
   - Or from the terminal output URL

2. Open Chrome DevTools by pressing `F12` or `Ctrl + Shift + I`

3. Click the **Device Toolbar** icon (top-left of DevTools, looks like a phone/tablet icon)
   - Or press `Ctrl + Shift + M` (or `Cmd + Shift + M` on Mac)

4. Select a mobile device from the dropdown:
   - iPhone 12/13/14/15
   - iPad
   - Galaxy S21
   - Or set custom dimensions

5. Use the responsive design mode to test different screen sizes

### Option 3: Responsive Design Mode

1. Open DevTools (`F12`)
2. Click the **Responsive Design Mode** button
3. Choose different device sizes and orientations (Portrait/Landscape)

This allows you to verify the CareWell Clinic app works correctly on mobile devices before deployment.

## Flutter terminal controls

- `r`: Hot reload changes made to source files.
- `R`: Hot restart the application.
- `q`: Quit and stop the application.

## Troubleshooting

Check available Flutter devices:

```bash
flutter devices
```

Check Flutter installation and dependencies:

```bash
flutter doctor
flutter pub get
```

If port `34381` is already in use, stop the old process or start with another port:

```bash
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 34382
```

Then open:

http://localhost:34382
