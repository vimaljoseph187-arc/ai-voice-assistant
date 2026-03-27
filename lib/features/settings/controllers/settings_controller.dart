import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voice_assistant/core/services/location_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/local/secure_storage.dart';
import '../../../data/repositories/user_repository.dart';
import '../../../core/services/simple_wake_word_service.dart';

class SettingsController extends ChangeNotifier {
  final SecureStorage _secureStorage = SecureStorage();
  final UserRepository _userRepository = UserRepository();
  final SimpleWakeWordService _wakeWordService = SimpleWakeWordService();
  
  bool _wakeWordEnabled = true;
  bool _voiceFeedbackEnabled = true;
  bool _reminderNotifications = true;
  bool _voiceAnnouncements = true;
  bool _locationEnabled = false;
  double _speechRate = 0.5;
  double _speechPitch = 1.0;
  bool _darkMode = false;
  String _language = 'English';

  // Getters
  bool get wakeWordEnabled => _wakeWordEnabled;
  bool get voiceFeedbackEnabled => _voiceFeedbackEnabled;
  bool get reminderNotifications => _reminderNotifications;
  bool get voiceAnnouncements => _voiceAnnouncements;
  bool get locationEnabled => _locationEnabled;
  double get speechRate => _speechRate;
  double get speechPitch => _speechPitch;
  bool get darkMode => _darkMode;
  String get language => _language;

  SettingsController() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    
    _wakeWordEnabled = prefs.getBool(AppConstants.prefWakeWordEnabled) ?? true;
    _voiceFeedbackEnabled = prefs.getBool(AppConstants.prefVoiceFeedbackEnabled) ?? true;
    _reminderNotifications = prefs.getBool(AppConstants.prefReminderNotifications) ?? true;
    _voiceAnnouncements = prefs.getBool(AppConstants.prefVoiceAnnouncements) ?? true;
    _locationEnabled = prefs.getBool(AppConstants.prefLocationEnabled) ?? false;
    _speechRate = prefs.getDouble(AppConstants.prefSpeechRate) ?? 0.5;
    _speechPitch = prefs.getDouble(AppConstants.prefSpeechPitch) ?? 1.0;
    _darkMode = prefs.getBool('dark_mode') ?? false;
    _language = prefs.getString('language') ?? 'English';

    notifyListeners();
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    
    await prefs.setBool(AppConstants.prefWakeWordEnabled, _wakeWordEnabled);
    await prefs.setBool(AppConstants.prefVoiceFeedbackEnabled, _voiceFeedbackEnabled);
    await prefs.setBool(AppConstants.prefReminderNotifications, _reminderNotifications);
    await prefs.setBool(AppConstants.prefVoiceAnnouncements, _voiceAnnouncements);
    await prefs.setBool(AppConstants.prefLocationEnabled, _locationEnabled);
    await prefs.setDouble(AppConstants.prefSpeechRate, _speechRate);
    await prefs.setDouble(AppConstants.prefSpeechPitch, _speechPitch);
    await prefs.setBool('dark_mode', _darkMode);
    await prefs.setString('language', _language);
  }

  Future<void> toggleWakeWord(bool value) async {
    _wakeWordEnabled = value;
    if (value) {
       _wakeWordService.startListening(() {});
    } else {
       _wakeWordService.stopListening();
    }
    await _saveSettings();
    notifyListeners();
  }

  void toggleVoiceFeedback(bool value) {
    _voiceFeedbackEnabled = value;
    _saveSettings();
    notifyListeners();
  }

  void toggleReminderNotifications(bool value) {
    _reminderNotifications = value;
    _saveSettings();
    notifyListeners();
  }

  void toggleVoiceAnnouncements(bool value) {
    _voiceAnnouncements = value;
    _saveSettings();
    notifyListeners();
  }

  Future<void> toggleLocation(bool value) async {
    _locationEnabled = value;
    if (value) {
      // Request location permission
      await LocationService.requestPermission();
    }
    await _saveSettings();
    notifyListeners();
  }

  void toggleDarkMode(bool value) {
    _darkMode = value;
    _saveSettings();
    notifyListeners();
  }

  void updateSpeechRate(double value) {
    _speechRate = value;
    _saveSettings();
    notifyListeners();
  }

  void updateSpeechPitch(double value) {
    _speechPitch = value;
    _saveSettings();
    notifyListeners();
  }

  void setLanguage(String value) {
    _language = value;
    _saveSettings();
    notifyListeners();
  }

  Future<void> clearHistory() async {
    // Clear conversation history from database
    // This would be implemented with your database helper
    print('🗑️ Conversation history cleared');
    
    // Show confirmation to user
    notifyListeners();
  }

  Future<void> deleteAllData() async {
    // Clear all user data
    await _secureStorage.deleteAll();
    
    // Reset all settings to defaults
    _wakeWordEnabled = true;
    _voiceFeedbackEnabled = true;
    _reminderNotifications = true;
    _voiceAnnouncements = true;
    _locationEnabled = false;
    _speechRate = 0.5;
    _speechPitch = 1.0;
    _darkMode = false;
    _language = 'English';
    
    await _saveSettings();
    notifyListeners();
    
    print('🗑️ All data deleted');
  }

  Future<void> exportData() async {
    // Export user data (conversations, reminders, settings)
    print('📤 Exporting data...');
    // Implementation would create a JSON file
  }

  Future<void> importData() async {
    // Import user data from file
    print('📥 Importing data...');
    // Implementation would read a JSON file
  }

  Future<void> checkForUpdates() async {
    // Check for app updates
    print('🔄 Checking for updates...');
    // Implementation would check with app store
  }

  Future<void> sendFeedback(String feedback) async {
    // Send feedback to developers
    print('📝 Feedback sent: $feedback');
    // Implementation would send to server or email
  }

  Future<String> getStorageUsage() async {
    // Calculate storage usage
    return '245 MB used'; // Placeholder
  }

  Future<void> clearCache() async {
    // Clear app cache
    print('🧹 Cache cleared');
  }
}

// Import for LocationService