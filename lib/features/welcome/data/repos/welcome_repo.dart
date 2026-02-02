import 'package:shared_preferences/shared_preferences.dart';

abstract class WelcomeRepository {
  Future<String> getOrCreateGuestId();
  Future<String?> getGuestName();
  Future<void> setGuestName(String name);
  Future<void> clearGuestData();
}

class WelcomeRepositoryImpl implements WelcomeRepository {
  final SharedPreferences _prefs;
  static const _guestIdKey = 'guest_id';
  static const _guestNameKey = 'guest_name';

  WelcomeRepositoryImpl(this._prefs);

  @override
  Future<String> getOrCreateGuestId() async {
    String? guestId = _prefs.getString(_guestIdKey);
    if (guestId == null) {
      guestId = DateTime.now().millisecondsSinceEpoch.toString();
      await _prefs.setString(_guestIdKey, guestId);
    }
    return guestId;
  }

  @override
  Future<String?> getGuestName() async {
    return _prefs.getString(_guestNameKey);
  }

  @override
  Future<void> setGuestName(String name) async {
    await _prefs.setString(_guestNameKey, name);
  }

  @override
  Future<void> clearGuestData() async {
    await _prefs.remove(_guestIdKey);
    await _prefs.remove(_guestNameKey);
  }
}
