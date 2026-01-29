# Firebase Setup Guide

Follow these steps to set up Firebase for the Ketabna app:

## 1. Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project" or select an existing project
3. Follow the setup wizard

## 2. Enable Authentication

1. In Firebase Console, go to **Authentication** > **Sign-in method**
2. Enable **Email/Password** provider
3. Click "Save"

## 3. Set up Firestore Database

1. Go to **Firestore Database**
2. Click "Create database"
3. Start in **test mode** (for development)
4. Choose your preferred location
5. Click "Enable"

### Firestore Security Rules (for development)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## 4. Android Setup

1. In Firebase Console, click the Android icon
2. Register your app:
   - Package name: `com.example.ketabna` (or your package name)
   - App nickname: Ketabna Android
   - Debug signing certificate SHA-1 (optional for now)
3. Download `google-services.json`
4. Place it in `android/app/google-services.json`
5. Update `android/build.gradle`:
   ```gradle
   buildscript {
       dependencies {
           classpath 'com.google.gms:google-services:4.4.0'
       }
   }
   ```
6. Update `android/app/build.gradle`:
   ```gradle
   apply plugin: 'com.google.gms.google-services'
   ```

## 5. iOS Setup

1. In Firebase Console, click the iOS icon
2. Register your app:
   - Bundle ID: `com.example.ketabna` (or your bundle ID)
   - App nickname: Ketabna iOS
3. Download `GoogleService-Info.plist`
4. Place it in `ios/Runner/GoogleService-Info.plist`
5. Open `ios/Runner.xcworkspace` in Xcode
6. Drag `GoogleService-Info.plist` into the Runner folder in Xcode

## 6. Install FlutterFire CLI

```bash
dart pub global activate flutterfire_cli
```

## 7. Configure Firebase for Flutter

```bash
flutterfire configure
```

This will:

- Detect your Firebase projects
- Configure Firebase for both Android and iOS
- Generate `firebase_options.dart`

## 8. Verify Setup

Run the app and test authentication:

- Sign up with a new email
- Login with existing credentials
- Test password reset

## Notes

- Make sure `google-services.json` and `GoogleService-Info.plist` are in `.gitignore`
- Update Firestore security rules for production
- Enable Firebase Analytics if needed
- Configure Firebase Cloud Messaging (FCM) for push notifications later
