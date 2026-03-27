import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';


class SecureStorage {
  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock,
    ),
  );

  static const String _userTokenKey = 'user_token';
  static const String _userIdKey = 'user_id';
  static const String _voiceProfilesKey = 'voice_profiles';
  static const String _settingsKey = 'app_settings';

  // User token
  Future<void> saveUserToken(String token) async {
    await _storage.write(key: _userTokenKey, value: token);
  }

  Future<String?> getUserToken() async {
    return await _storage.read(key: _userTokenKey);
  }

  // User ID
  Future<void> saveUserId(String userId) async {
    await _storage.write(key: _userIdKey, value: userId);
  }

  Future<String?> getUserId() async {
    return await _storage.read(key: _userIdKey);
  }

  // Voice profiles
  Future<void> saveVoiceProfiles(List<Map<String, dynamic>> profiles) async {
    final encoded = jsonEncode(profiles);
    await _storage.write(key: _voiceProfilesKey, value: encoded);
  }

  Future<List<Map<String, dynamic>>> getVoiceProfiles() async {
    final encoded = await _storage.read(key: _voiceProfilesKey);
    if (encoded != null) {
      return List<Map<String, dynamic>>.from(jsonDecode(encoded));
    }
    return [];
  }

  // Settings
  Future<void> saveSettings(Map<String, dynamic> settings) async {
    final encoded = jsonEncode(settings);
    await _storage.write(key: _settingsKey, value: encoded);
  }

  Future<Map<String, dynamic>> getSettings() async {
    final encoded = await _storage.read(key: _settingsKey);
    if (encoded != null) {
      return Map<String, dynamic>.from(jsonDecode(encoded));
    }
    return {};
  }

  // Generic methods
  Future<void> saveString(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  Future<String?> getString(String key) async {
    return await _storage.read(key: key);
  }

  Future<void> deleteKey(String key) async {
    await _storage.delete(key: key);
  }

  Future<void> deleteAll() async {
    await _storage.deleteAll();
  }
}