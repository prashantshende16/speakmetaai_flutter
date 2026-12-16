import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/config/app_config.dart';

class LocalStorageService extends GetxService {
  static const String _keyBackendUrl = 'backend_base_url';
  static const String _keyIsDarkMode = 'is_dark_mode';
  static const String _keyAuthToken = 'auth_access_token';

  late final SharedPreferences _prefs;

  Future<LocalStorageService> init() async {
    _prefs = await SharedPreferences.getInstance();
    return this;
  }

  String get backendUrl =>
      _prefs.getString(_keyBackendUrl) ?? AppConfig.defaultBackendUrl;

  Future<void> setBackendUrl(String url) async {
    await _prefs.setString(_keyBackendUrl, url.trim());
  }

  bool get isDarkMode => _prefs.getBool(_keyIsDarkMode) ?? false;

  Future<void> setDarkMode(bool value) async {
    await _prefs.setBool(_keyIsDarkMode, value);
  }

  String? get authToken {
    final token = _prefs.getString(_keyAuthToken);
    if (token == null || token.trim().isEmpty) return null;
    return token;
  }

  Future<void> setAuthToken(String token) async {
    await _prefs.setString(_keyAuthToken, token.trim());
  }

  Future<void> clearAuthToken() async {
    await _prefs.remove(_keyAuthToken);
  }
}
