# PitStop PK

A Flutter car-services and roadside-help marketplace for Islamabad. The interface includes customer and provider flows, service discovery, bookings, emergency requests, and an AI chat screen.

## Project status

This source snapshot is in development. The supplied folder does not include the service implementations imported from lib/services/. Restore ai_service.dart, auth_service.dart, location_controller.dart, repository.dart, and seed_service.dart before building. The app has not been verified to run from this snapshot.

## Setup

1. Install Flutter and the toolchain for your target platform.
2. Restore the missing service files and run flutter pub get.
3. Configure your own Firebase project with FlutterFire, enabling Email/Password authentication and Cloud Firestore. Keep local Firebase configuration out of source control.
4. Review and test firestore.rules in the Firebase emulator before deployment. The development-only demo write exception from the supplied rules has been removed.
5. Run flutter analyze, flutter test, and flutter run.

## Security

The original source contained a hardcoded AI API key. It has been removed from this snapshot. Revoke and rotate that key with its provider. Keep production AI credentials on a server and use an authenticated backend endpoint from the app.

## Structure

- lib/features/ contains the application screens.
- lib/app/ contains configuration, theme, and utilities.
- lib/shared/ contains models and shared widgets.
- firestore.rules contains the starting point for Firestore access rules.

## App screenshots

| Home | Bookings | SOS | AI assistant |
| --- | --- | --- | --- |
| ![Home](docs/screenshots/home.png) | ![Bookings](docs/screenshots/bookings.png) | ![SOS](docs/screenshots/sos.png) | ![AI](docs/screenshots/ai.png) |

The SOS location label is hidden in the preview for privacy.
