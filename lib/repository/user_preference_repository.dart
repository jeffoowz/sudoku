import 'package:flutter/foundation.dart';
import 'package:sudoku/model/user_preference.dart';
import 'package:sudoku/provider/db_provider.dart';

final ValueNotifier<UserPreference> userPreferenceNotifier = ValueNotifier<UserPreference>(UserPreference());

class UserPreferenceRepository {
  final DatabaseProvider _dbProvider;

  UserPreferenceRepository({DatabaseProvider? dbProvider}) : _dbProvider = dbProvider ?? DatabaseProvider();

  Future<UserPreference> getPreferences() async {
    final db = await _dbProvider.getDBConnect();
    final maps = await db.query('user_preferences', limit: 1);
    if (maps.isEmpty) {
      final defaultPref = UserPreference();
      await savePreferences(defaultPref);
      return defaultPref;
    }
    final pref = UserPreference.fromMap(maps.first);
    userPreferenceNotifier.value = pref;
    return pref;
  }

  Future<void> savePreferences(UserPreference preference) async {
    final db = await _dbProvider.getDBConnect();
    await db.delete('user_preferences');
    await db.insert('user_preferences', preference.toMap());
    userPreferenceNotifier.value = preference;
  }
}
