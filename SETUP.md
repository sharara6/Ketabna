# Ketabna - Setup Instructions

## Quick Start

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Set Up Firebase

Follow the detailed instructions in [firebase_setup.md](./firebase_setup.md)

**Quick steps:**

1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
2. Enable Authentication (Email/Password)
3. Enable Firestore Database
4. Run `flutterfire configure` to generate Firebase configuration files
5. Update `lib/main.dart` to use the generated `firebase_options.dart`

### 3. Run the App

```bash
flutter run
```

## Project Structure

```
lib/
├── core/
│   ├── constants/       # App constants (cities, genres, etc.)
│   ├── router/          # Navigation (go_router)
│   ├── theme/           # App theme and styling
│   └── utils/           # Validators and utilities
├── features/
│   └── auth/
│       ├── data/
│       │   └── repositories/  # Auth repository (Firebase)
│       ├── domain/
│       │   └── models/        # User model
│       └── presentation/
│           ├── providers/     # Riverpod providers
│           └── screens/       # UI screens
└── main.dart
```

## Features Implemented

✅ **Authentication**

- Email/Password login
- User registration
- Password reset
- Firebase Auth integration
- Firestore user document creation

## Next Steps (Stage 1 - Remaining)

- [ ] Onboarding flow (city, neighborhood, genres, languages selection)
- [ ] Profile photo upload
- [ ] Profile screen (view/edit)
- [ ] Bio editing

## Testing

Test the authentication flow:

1. Sign up with a new email
2. Login with credentials
3. Test password reset functionality
4. Verify user document is created in Firestore

## Troubleshooting

### Firebase not initialized

- Make sure you've run `flutterfire configure`
- Check that `firebase_options.dart` exists
- Update `main.dart` to import and use `firebase_options.dart`

### Build errors

- Run `flutter clean` then `flutter pub get`
- Make sure all dependencies are compatible with Flutter 3.16+

### Authentication errors

- Verify Email/Password is enabled in Firebase Console
- Check Firestore security rules allow user document creation
