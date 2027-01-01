VIETWEATHER UI REFACTOR

This package splits the uploaded app_screens.dart into smaller files.
Copy the contents of this lib/ folder into your project's lib/ folder,
merging with existing folders (do not overwrite state/, models/ or other files).

Existing imports of screens/app_screens.dart remain supported through the barrel export.
The UI classes keep their original public names: OverviewScreen, PlacesScreen,
SearchScreen, SettingsScreen.

After copying:
  dart format lib
  flutter analyze
  flutter run

Important: This is a structural refactor of the uploaded source only. It has not
been compiled against your complete project; verify imports and analyzer output.
