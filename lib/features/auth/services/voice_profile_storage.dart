// lib/features/auth/services/voice_profile_storage.dart
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class VoiceProfileStorage {
  static final VoiceProfileStorage _instance = VoiceProfileStorage._internal();
  factory VoiceProfileStorage() => _instance;
  VoiceProfileStorage._internal();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  
  static const String _profileKey = 'voice_profile';
  static const String _userIdKey = 'user_id';

  // Save voice profile permanently (until app uninstall)
  Future<void> saveVoiceProfile(Map<String, dynamic> profile) async {
    await _storage.write(
      key: _profileKey,
      value: jsonEncode(profile),
    );
  }

  // Load voice profile
  Future<Map<String, dynamic>?> loadVoiceProfile() async {
    String? profileJson = await _storage.read(key: _profileKey);
    if (profileJson != null) {
      return jsonDecode(profileJson);
    }
    return null;
  }

  // Save user ID
  Future<void> saveUserId(String userId) async {
    await _storage.write(key: _userIdKey, value: userId);
  }

  // Load user ID
  Future<String?> loadUserId() async {
    return await _storage.read(key: _userIdKey);
  }

  // Check if user has enrolled voice
  Future<bool> hasVoiceEnrolled() async {
    return await _storage.containsKey(key: _profileKey);
  }

  // Delete voice profile (only when app is uninstalled)
  Future<void> deleteVoiceProfile() async {
    await _storage.delete(key: _profileKey);
    await _storage.delete(key: _userIdKey);
  }
}