# Flutter Project Setup Guide

This document explains how to set up a Flutter development environment and run a Flutter project on a local device (Android/iOS).

---

## 1. System Requirements

Before installing Flutter, make sure your system meets these requirements:

### Windows
- Windows 10 or later (64-bit)
- At least 8 GB RAM recommended
- 2.8 GB disk space (not including IDE/tools)

### macOS
- macOS 11 or later
- Xcode required for iOS development
- At least 8 GB RAM recommended

### Linux
- 64-bit Linux distribution
- Required tools: bash, curl, git

---

## 2. Install Flutter SDK

1. Go to the official Flutter website:
   https://docs.flutter.dev/get-started/install

2. Download Flutter SDK for your operating system.

3. Extract the zip file to a permanent location:

Windows example:
```
C:\src\flutter
```

macOS/Linux example:
```
~/development/flutter
```

---

## 3. Add Flutter to PATH

Add Flutter to your system PATH so it can be accessed from the terminal.

### Windows
1. Open Environment Variables
2. Edit the PATH variable
3. Add:
```
C:\src\flutter\bin
```

### macOS/Linux
Add this line to `.bashrc`, `.zshrc`, or `.profile`:
```
export PATH="$PATH:~/development/flutter/bin"
```

Restart terminal after updating PATH.

---

## 4. Verify Installation

Run:
```
flutter doctor
```

Flutter Doctor checks dependencies and shows what is missing.
Install any required tools it suggests.

---

## 5. Install IDE

You can use any IDE, but recommended:

### Option 1: VS Code
- Install VS Code
- Install Flutter extension
- Install Dart extension

### Option 2: Android Studio
- Install Android Studio
- Install Flutter plugin
- Install Dart plugin
- Install Android SDK

---

## 6. Setup Android Emulator

1. Open Android Studio
2. Open Device Manager
3. Create Virtual Device
4. Choose a device profile
5. Download system image
6. Launch emulator

OR connect a real Android device with USB debugging enabled.

---

## 7. Setup iOS Simulator (macOS only)

1. Install Xcode from App Store
2. Open Xcode → Settings → Platforms
3. Install iOS Simulator
4. Run:
```
open -a Simulator
```

---

## 8. Create a New Flutter Project

Run:
```
flutter create my_app
```

Navigate into project:
```
cd my_app
```

Open in IDE:
```
code .
```

---

## 9. Run the Project

Make sure emulator or device is connected.

Check devices:
```
flutter devices
```

Run app:
```
flutter run
```

---

## 10. Running Existing Flutter Project

If you cloned/downloaded a project:

1. Navigate into project folder
```
cd project_name
```

2. Install dependencies
```
flutter pub get
```

3. Run project
```
flutter run
```

---

## 11. Common Issues

### Gradle build failed
```
flutter clean
flutter pub get
```

### Device not detected
- Enable USB debugging
- Accept device permissions
- Restart adb:
```
adb kill-server
adb start-server
```

### iOS build issues
```
cd ios
pod install
```

---

## 12. Useful Commands

```
flutter doctor      → Check environment
flutter clean       → Clean build files
flutter pub get     → Install dependencies
flutter run         → Run app
flutter build apk   → Build Android APK
flutter build ios   → Build iOS app
```

---

## 13. Next Steps

- Learn Flutter widgets
- Explore state management
- Setup Git for version control
- Add Firebase or backend integration

---

Flutter is now ready to use. Happy coding! 🚀

