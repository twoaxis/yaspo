# YASPO Mobile App

This is the official mobile application for the YASPO learning management system, built natively with Flutter. It provides students and educators with access to announcements, assignments, grades, and live video meetings on the go.

## Compiling for Your Self-Hosted Server

Because YASPO is self-hosted, you must point the mobile app to your own server before compiling it.

1. Open `lib/core/api_url.dart`.
2. Change the `baseUrl` string to point to your deployed backend URL:
   ```dart
   // Example for a production domain
   const String baseUrl = 'https://yaspo.example.com/api';
   
   // Example for local testing (Android Emulator)
   const String baseUrl = 'http://10.0.2.2:8080/api';
   ```

## Firebase Configuration

To enable push notifications and analytics, you will need to connect the app to your own Firebase project.
1. Create a project in the [Firebase Console](https://console.firebase.google.com/).
2. Run `flutterfire configure` to automatically generate the `firebase_options.dart` file and configure iOS/Android environments.
3. Replace the placeholder GoogleService files with your generated ones if doing it manually.

## Building

To build the APK for Android:
```bash
flutter build apk --release
```

To build for iOS:
```bash
flutter build ios --release
```
