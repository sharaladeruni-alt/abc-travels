# ABC Travels (Flutter)

Offline-capable tourist app. Features: destination browsing, search & filter
(text / category / budget), favourites, trip planner (create / edit / delete),
offline storage with SQLite.

## Setup
1. Install Flutter (stable, Dart >= 3.0) and run `flutter doctor`.
2. Create platform folders in this directory:  `flutter create . --project-name abc_travels`
   (keep the existing `lib/`, `pubspec.yaml` and `test/`).
3. `flutter pub get`
4. `flutter run`   (Android emulator / physical device)
5. `flutter test`
6. Release build: `flutter build apk --release`  or  `flutter build appbundle`

## Android permission
Add to `android/app/src/main/AndroidManifest.xml` (above `<application>`) so images load:
`<uses-permission android:name="android.permission.INTERNET"/>`

## Structure
- `models/`     Destination, Trip (OOP data classes)
- `data/`       seed data inserted on first launch
- `services/`   DatabaseService (SQLite)
- `providers/`  DestinationProvider, TripProvider (state management)
- `screens/`    UI screens and navigation targets
- `widgets/`    reusable widgets
- `utils/`      validators, AppException
