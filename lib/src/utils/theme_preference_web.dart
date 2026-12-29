import 'package:web/web.dart' as web;

const _key = 'alderwick.darkMode';

Future<bool> loadStoredDarkModePreference() async =>
    web.window.localStorage.getItem(_key) == 'true';

Future<void> saveStoredDarkModePreference(bool enabled) async {
  web.window.localStorage.setItem(_key, enabled.toString());
}
