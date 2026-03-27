import 'dart:async';
import 'package:flutter/material.dart';
import '../../../data/local/secure_storage.dart';
import '../../../data/repositories/user_repository.dart';
import '../../../core/models/user_model.dart';

class VoiceAuthController extends ChangeNotifier {
  final SecureStorage _secureStorage = SecureStorage();
  final UserRepository _userRepository = UserRepository();
  
  List<UserModel> _profiles = [];
  UserModel? _currentUser;

  List<UserModel> get profiles => _profiles;
  UserModel? get currentUser => _currentUser;

  VoiceAuthController() {
    _loadProfiles();
  }

  Future<void> _loadProfiles() async {
    _profiles = await _userRepository.getAllUsers();
    _currentUser = await _userRepository.getCurrentUser();
    notifyListeners();
  }

  Future<void> addProfile(String name) async {
    final user = await _userRepository.createUser(name);
    _profiles.add(user);
    _currentUser = user;
    notifyListeners();
  }

  Future<bool> verifyVoice(String audioSample) async {
    // Simplified voice verification
    // In production, use actual voice recognition
    await Future.delayed(const Duration(seconds: 1));
    return _profiles.isNotEmpty;
  }

  Future<void> deleteProfile(String id) async {
    await _userRepository.deleteUser(id);
    _profiles.removeWhere((p) => p.id == id);
    if (_currentUser?.id == id) {
      _currentUser = null;
    }
    notifyListeners();
  }

  Future<void> setCurrentUser(String id) async {
    _currentUser = await _userRepository.getUser(id);
    if (_currentUser != null) {
      await _secureStorage.saveUserId(id);
    }
    notifyListeners();
  }

  Future<void> logout() async {
    await _secureStorage.deleteKey('user_id');
    _currentUser = null;
    notifyListeners();
  }
}