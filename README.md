# mymedapp — Medicine Reminder App

A Flutter mobile application for managing medication schedules with Firebase Auth, Firestore, and local push notifications.

---

## Tech Stack
- **Flutter** (cross-platform mobile)
- **Dart** (application logic)
- **Firebase Auth** (login / signup / logout)
- **Cloud Firestore** (medicine & history data)
- **flutter_local_notifications** (scheduled reminders)
- **Google Fonts — Poppins**

---

## Project Structure

```
lib/
├── main.dart                   # Entry point, Firebase init, theme
├── firebase_options.dart       # Firebase config (from google-services.json)
├── models/
│   ├── medicine_model.dart     # Medicine data model
│   └── history_model.dart      # History data model
├── services/
│   ├── firestore_service.dart  # All Firestore CRUD operations
│   └── notification_service.dart # Local notifications scheduling
└── screens/
    ├── auth_wrapper.dart        # Auth state listener
    ├── login_screen.dart        # Login UI
    ├── signup_screen.dart       # Signup UI
    ├── home_screen.dart         # Main shell with bottom nav
    ├── medicines_tab.dart       # Medicines list tab
    ├── history_tab.dart         # History tab
    └── add_medicine_screen.dart # Add medicine form
```

---

## Setup Instructions

### Step 1 — Prerequisites
- Flutter SDK installed (`flutter --version`)
- Android Studio / VS Code
- Android emulator or physical device (Android 5.0+ / API 21+)

### Step 2 — Clone & Install

```bash
# Copy all project files to your machine, then:
cd mymedapp
flutter pub get
```

### Step 3 — Firebase Setup

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Open project **mymedapp-d9486**
3. Enable **Email/Password** authentication:
   - Firebase Console → Authentication → Sign-in method → Email/Password → Enable
4. Create **Firestore Database**:
   - Firebase Console → Firestore Database → Create database → Start in **test mode** (or use the rules in `firestore.rules`)
5. The `google-services.json` is already placed at `android/app/google-services.json`

### Step 4 — Firestore Rules (Important!)
Go to Firestore → Rules and paste:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /medicines/{docId} {
      allow read, write: if request.auth != null && request.auth.uid == resource.data.uid;
      allow create: if request.auth != null && request.auth.uid == request.resource.data.uid;
    }
    match /history/{docId} {
      allow read, write: if request.auth != null && request.auth.uid == resource.data.uid;
      allow create: if request.auth != null && request.auth.uid == request.resource.data.uid;
    }
  }
}
```

### Step 5 — Run the App

```bash
flutter run
```

---

## Features

| Feature | Status |
|---|---|
| Sign Up with name, email, password | ✅ |
| Login with email & password | ✅ |
| Logout with confirmation dialog | ✅ |
| Add medicine (name, dosage, time, frequency) | ✅ |
| Real-time medicine list from Firestore | ✅ |
| Mark medicine as taken / pending | ✅ |
| Delete medicine | ✅ |
| Local push notification at scheduled time (daily repeat) | ✅ |
| Instant notification on add | ✅ |
| Medicine history tracking (taken / missed / pending) | ✅ |
| Summary cards (total / taken / pending) | ✅ |
| Poppins font, green minimal design | ✅ |

---

## Troubleshooting

**Build error: `google-services.json`**
→ Make sure `android/app/google-services.json` exists.

**Notification not showing on Android 13+**
→ App will ask for notification permission on first launch. Accept it.

**Firestore permission denied**
→ Make sure you set Firestore rules as above OR temporarily use test mode.

**`flutter pub get` fails**
→ Run `flutter clean` then `flutter pub get` again.

---

## Team
- E. Mounika (23C31A0558)
- B. Koushik (23C31A0528)
- G. Harshitha (24C35A0503)
- E. Srujan (23C31A0552)

Guide: Mr. N. Devender, Associate Professor, BITS Narsampet
