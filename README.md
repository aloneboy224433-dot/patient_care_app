# Patient Care System

A single patient care monitoring system inspired by OpenEMR, built with Flutter.

## Features

- **Role-based access**: Nurse and Supervisor dashboards
- **Patient monitoring**: Vitals, meals, hygiene, toileting, exercise tracking
- **Offline-first**: SQLite database with local storage
- **Notifications**: Scheduled reminders for meals, vitals, and medications
- **Audit logging**: Track all user actions
- **Export reports**: PDF generation and sharing
- **Shift management**: Day and night shift tracking

## Default Users

| Username | Password | Role |
|----------|----------|------|
| super1 | super1pass | Supervisor |
| super2 | super2pass | Supervisor |
| nurse1 | nurse1pass | Nurse |
| nurse2 | nurse2pass | Nurse |
| nurse3 | nurse3pass | Nurse |

## Getting Started

1. Install Flutter (version 3.24.0 or higher)
2. Run `flutter pub get`
3. Run `flutter run` for development
4. Run `flutter build apk --release` for release build

## GitHub Actions

The project includes a GitHub Actions workflow that automatically builds the APK on every push to the main branch.

## Architecture

- Clean Architecture with BLoC pattern
- Repository pattern for data access
- Offline-first with SQLite
- Future-ready for API integration
