import '../local/database_helper.dart';
import '../local/secure_storage.dart';
import '../../core/models/user_model.dart';

class UserRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final SecureStorage _secureStorage = SecureStorage();

  // Get current user from secure storage
  Future<UserModel?> getCurrentUser() async {
    final userId = await _secureStorage.getUserId();
    if (userId != null) {
      return await getUser(userId);
    }
    return null;
  }

  // Get user by ID - THIS IS THE MISSING METHOD
  Future<UserModel?> getUser(String id) async {
    return await _dbHelper.getUser(id);
  }

  // Create a new user
  Future<UserModel> createUser(String name) async {
    final user = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      createdAt: DateTime.now(),
      lastActive: DateTime.now(),
    );

    await _dbHelper.insertUser(user);
    await _secureStorage.saveUserId(user.id);
    
    return user;
  }

  // Get all users
  Future<List<UserModel>> getAllUsers() async {
    return await _dbHelper.getUsers();
  }

  // Update user
  Future<void> updateUser(UserModel user) async {
    await _dbHelper.updateUser(user);
  }

  // Delete user
  Future<void> deleteUser(String id) async {
    await _dbHelper.deleteUser(id);
    final currentId = await _secureStorage.getUserId();
    if (currentId == id) {
      await _secureStorage.deleteKey('user_id');
    }
  }

  // Update last active timestamp
  Future<void> updateLastActive(String id) async {
    final user = await getUser(id);
    if (user != null) {
      final updated = UserModel(
        id: user.id,
        name: user.name,
        createdAt: user.createdAt,
        lastActive: DateTime.now(),
        preferences: user.preferences,
        voiceSamples: user.voiceSamples,
        isActive: user.isActive,
      );
      await _dbHelper.updateUser(updated);
    }
  }

  // Save user preference
  Future<void> savePreference(String key, dynamic value) async {
    final user = await getCurrentUser();
    if (user != null) {
      final preferences = Map<String, dynamic>.from(user.preferences);
      preferences[key] = value;
      
      final updated = UserModel(
        id: user.id,
        name: user.name,
        createdAt: user.createdAt,
        lastActive: DateTime.now(),
        preferences: preferences,
        voiceSamples: user.voiceSamples,
        isActive: user.isActive,
      );
      await _dbHelper.updateUser(updated);
    }
  }

  // Get user preference
  Future<dynamic> getPreference(String key) async {
    final user = await getCurrentUser();
    return user?.preferences[key];
  }

  // Add voice sample
  Future<void> addVoiceSample(String userId, String samplePath) async {
    final user = await getUser(userId);
    if (user != null) {
      final samples = List<String>.from(user.voiceSamples)..add(samplePath);
      final updated = UserModel(
        id: user.id,
        name: user.name,
        createdAt: user.createdAt,
        lastActive: DateTime.now(),
        preferences: user.preferences,
        voiceSamples: samples,
        isActive: user.isActive,
      );
      await _dbHelper.updateUser(updated);
    }
  }

  // Clear all voice samples
  Future<void> clearVoiceSamples(String userId) async {
    final user = await getUser(userId);
    if (user != null) {
      final updated = UserModel(
        id: user.id,
        name: user.name,
        createdAt: user.createdAt,
        lastActive: DateTime.now(),
        preferences: user.preferences,
        voiceSamples: [],
        isActive: user.isActive,
      );
      await _dbHelper.updateUser(updated);
    }
  }
}