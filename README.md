# MEW

MEW is an Android-first, offline virtual pet game. It opens directly into a short welcome flow and first pet adoption; it has no accounts, login, backend, or required network connection. Pet care and game progress are stored on-device in a Hive box.

## Run

```sh
flutter pub get
flutter run
```

Release APK:

```sh
flutter build apk --release
```

## Play

- Meet Luna, Milo, Mimi, or Coco and optionally set local nicknames.
- Feed, play with, pet, bathe, train, heal, and put pets to sleep. Pet stats, XP, levels, and supplies persist locally.
- Collect the daily gift, finish care missions, adopt more friends, browse your bag, and decorate the illustrated village.
- Open your pet’s care dashboard by tapping its portrait on Home.
- Edit the local profile, switch the light/dark theme, export a JSON backup, or restore a backup from Profile.

## Project notes

`lib/data/game_state.dart` contains the local game model and Hive-backed game state. `lib/app.dart` contains the Material 3 theme, GoRouter routes, onboarding, adoption, care, village, shop, and profile screens. Riverpod provides the game state. The Android application label is MEW.

Pet characters are rendered with native Flutter emoji and custom illustrated layouts, so the starter project has no remote or missing art assets. This keeps first launch small and supports offline play. The game currently uses local, text-based pet dialogue and does not need an AI service.

## Checks

```sh
dart format .
flutter analyze
flutter test
```

The test suite covers adoption, feeding, daily reward claims, and backup restore.
