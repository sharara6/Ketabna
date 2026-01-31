# Ketabna - BookSwap Egypt

A Flutter mobile application for Egyptian book lovers to swap books, join book clubs, and chat.

## Tech Stack

- **Flutter 3.16+** / **Dart 3.2+**
- **Firebase** (Auth, Firestore, Storage, FCM, Analytics)
- **Riverpod** (State Management)
- **go_router** (Navigation)

## Project Structure

```
lib/
├── core/
│   ├── router/          # Navigation configuration
│   ├── theme/           # App theme and styling
│   └── utils/           # Utility functions and validators
├── features/
│   └── auth/
│       ├── data/
│       │   └── repositories/  # Auth repository
│       ├── domain/
│       │   └── models/        # User model
│       └── presentation/
│           ├── providers/     # Riverpod providers
│           └── screens/      # Auth screens (Login, Signup, Reset Password)
└── main.dart
```

## Getting Started

### Prerequisites

- Flutter SDK 3.16 or higher
- Dart SDK 3.2 or higher
- Firebase project set up

### Setup Instructions

1. **Clone the repository**

   ```bash
   git clone <repository-url>
   cd Ketabna
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Firebase Setup**
   - Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
   - Enable Authentication (Email/Password)
   - Enable Firestore Database
   - Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Place them in the appropriate directories:
     - Android: `android/app/google-services.json`
     - iOS: `ios/Runner/GoogleService-Info.plist`

4. **Run the app**
   ```bash
   flutter run
   ```

## Features Implemented

### Stage 1: Authentication & User Profiles

✅ **Email/Password Authentication**

- Login screen
- Signup screen
- Password reset

🔄 **In Progress / Next Steps**

- Onboarding flow (city, neighborhood, genres, languages)
- Profile setup (photo upload, bio)
- Profile screen (view/edit)

## Development Status

Currently implementing Stage 1: Authentication & User Profiles. The authentication flow is complete with login, signup, and password reset functionality.

## License

MIT License - See LICENSE file for details
