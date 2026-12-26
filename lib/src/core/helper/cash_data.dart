import 'package:shared_preferences/shared_preferences.dart';

import 'package:e_commerce_elect/src/core/helper/catalog_selections.dart';

class Cash {
  static late SharedPreferences _preferences;
  static final selections = CatalogSelections(
    (key) => _preferences.getString(key),
    (key, value) => _preferences.setString(key, value),
  );
  static Future<void> init() async {
    _preferences = await SharedPreferences.getInstance();
  }

  static bool get welcomed => _preferences.getBool('circuit.welcomed') ?? false;
  static Future<void> finishWelcome() async {
    if (!await _preferences.setBool('circuit.welcomed', true)) {
      throw StateError('Storage unavailable');
    }
  }
}
