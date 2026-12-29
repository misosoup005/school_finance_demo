import 'theme_preference_stub.dart'
    if (dart.library.html) 'theme_preference_web.dart';

Future<bool> loadDarkModePreference() => loadStoredDarkModePreference();

Future<void> saveDarkModePreference(bool enabled) =>
    saveStoredDarkModePreference(enabled);
