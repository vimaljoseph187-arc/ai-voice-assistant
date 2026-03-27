// import 'dart:async';
// import 'package:sqflite/sqflite.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:path/path.dart';
// import '../../core/constants/app_constants.dart';
// import '../../core/models/reminder_model.dart';
// import '../../core/models/user_model.dart';

// class DatabaseHelper {
//   static Database? _database;

//   Future<Database> get database async {
//     if (_database != null) return _database!;
//     _database = await _initDatabase();
//     return _database!;
//   }

//   Future<Database> _initDatabase() async {
//     final documentsDirectory = await getApplicationDocumentsDirectory();
//     final path = join(documentsDirectory.path, AppConstants.dbName);
    
//     return await openDatabase(
//       path,
//       version: AppConstants.dbVersion,
//       onCreate: _onCreate,
//     );
//   }

//   Future _onCreate(Database db, int version) async {
//     // Users table
//     await db.execute('''
//       CREATE TABLE users(
//         id TEXT PRIMARY KEY,
//         name TEXT NOT NULL,
//         createdAt TEXT NOT NULL,
//         lastActive TEXT NOT NULL,
//         preferences TEXT,
//         voiceSamples TEXT,
//         isActive INTEGER DEFAULT 1
//       )
//     ''');

//     // Reminders table
//     await db.execute('''
//       CREATE TABLE reminders(
//         id TEXT PRIMARY KEY,
//         title TEXT NOT NULL,
//         description TEXT,
//         dateTime TEXT NOT NULL,
//         repeatType TEXT DEFAULT 'none',
//         isVoice INTEGER DEFAULT 1,
//         location TEXT,
//         createdAt TEXT NOT NULL,
//         isCompleted INTEGER DEFAULT 0,
//         completedAt TEXT,
//         createdBy TEXT
//       )
//     ''');

//     // Conversations table
//     await db.execute('''
//       CREATE TABLE conversations(
//         id INTEGER PRIMARY KEY AUTOINCREMENT,
//         userMessage TEXT NOT NULL,
//         assistantResponse TEXT NOT NULL,
//         timestamp TEXT NOT NULL,
//         userId TEXT
//       )
//     ''');

//     // Settings table
//     await db.execute('''
//       CREATE TABLE settings(
//         key TEXT PRIMARY KEY,
//         value TEXT NOT NULL
//       )
//     ''');
//   }

//   // Reminder methods
//   Future<void> insertReminder(ReminderModel reminder) async {
//     final db = await database;
//     await db.insert('reminders', reminder.toJson());
//   }

//   Future<List<ReminderModel>> getReminders({bool onlyActive = true}) async {
//     final db = await database;
//     String? where;
//     if (onlyActive) {
//       where = 'isCompleted = 0';
//     }
//     final result = await db.query(
//       'reminders',
//       where: where,
//       orderBy: 'dateTime ASC',
//     );
//     return result.map((json) => ReminderModel.fromJson(json)).toList();
//   }

//   Future<ReminderModel?> getReminder(String id) async {
//     final db = await database;
//     final result = await db.query(
//       'reminders',
//       where: 'id = ?',
//       whereArgs: [id],
//     );
//     if (result.isNotEmpty) {
//       return ReminderModel.fromJson(result.first);
//     }
//     return null;
//   }

//   Future<int> updateReminder(ReminderModel reminder) async {
//     final db = await database;
//     return await db.update(
//       'reminders',
//       reminder.toJson(),
//       where: 'id = ?',
//       whereArgs: [reminder.id],
//     );
//   }

//   Future<int> deleteReminder(String id) async {
//     final db = await database;
//     return await db.delete(
//       'reminders',
//       where: 'id = ?',
//       whereArgs: [id],
//     );
//   }

//   // User methods
//   Future<void> insertUser(UserModel user) async {
//   final db = await database;
//   await db.insert(
//     'users',
//     user.toJson(),
//     conflictAlgorithm: ConflictAlgorithm.replace,
//   );
// }

// // Get user by ID
// Future<UserModel?> getUser(String id) async {
//   final db = await database;
//   final result = await db.query(
//     'users',
//     where: 'id = ?',
//     whereArgs: [id],
//   );
  
//   if (result.isNotEmpty) {
//     return UserModel.fromJson(result.first);
//   }
//   return null;
// }

// // Get all users
// Future<List<UserModel>> getUsers() async {
//   final db = await database;
//   final result = await db.query('users', orderBy: 'name ASC');
//   return result.map((json) => UserModel.fromJson(json)).toList();
// }

// // Update user
// Future<int> updateUser(UserModel user) async {
//   final db = await database;
//   return await db.update(
//     'users',
//     user.toJson(),
//     where: 'id = ?',
//     whereArgs: [user.id],
//   );
// }

// // Delete user
// Future<int> deleteUser(String id) async {
//   final db = await database;
//   return await db.delete(
//     'users',
//     where: 'id = ?',
//     whereArgs: [id],
//   );
// }
//   // Future<void> insertUser(UserModel user) async {
//   //   final db = await database;
//   //   await db.insert('users', user.toJson());
//   // }

//   // Future<List<UserModel>> getUsers() async {
//   //   final db = await database;
//   //   final result = await db.query('users');
//   //   return result.map((json) => UserModel.fromJson(json)).toList();
//   // }

//   // Future<UserModel?> getUser(String id) async {
//   //   final db = await database;
//   //   final result = await db.query(
//   //     'users',
//   //     where: 'id = ?',
//   //     whereArgs: [id],
//   //   );
//   //   if (result.isNotEmpty) {
//   //     return UserModel.fromJson(result.first);
//   //   }
//   //   return null;
//   // }

//   // Future<int> updateUser(UserModel user) async {
//   //   final db = await database;
//   //   return await db.update(
//   //     'users',
//   //     user.toJson(),
//   //     where: 'id = ?',
//   //     whereArgs: [user.id],
//   //   );
//   // }

//   // Conversation methods
//   Future<void> saveConversation(String userMessage, String response, {String? userId}) async {
//     final db = await database;
//     await db.insert('conversations', {
//       'userMessage': userMessage,
//       'assistantResponse': response,
//       'timestamp': DateTime.now().toIso8601String(),
//       'userId': userId,
//     });
//   }

//   Future<List<Map<String, dynamic>>> getConversations({int limit = 50}) async {
//     final db = await database;
//     return await db.query(
//       'conversations',
//       orderBy: 'timestamp DESC',
//       limit: limit,
//     );
//   }

//   // Settings methods
//   Future<void> saveSetting(String key, String value) async {
//     final db = await database;
//     await db.insert(
//       'settings',
//       {'key': key, 'value': value},
//       conflictAlgorithm: ConflictAlgorithm.replace,
//     );
//   }

//   Future<String?> getSetting(String key) async {
//     final db = await database;
//     final result = await db.query(
//       'settings',
//       where: 'key = ?',
//       whereArgs: [key],
//     );
//     if (result.isNotEmpty) {
//       return result.first['value'] as String?;
//     }
//     return null;
//   }
// }



// lib/data/local/database_helper.dart
// lib/data/local/database_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:voice_assistant/core/models/reminder_model.dart';
import 'package:voice_assistant/core/models/user_model.dart';
import '../../features/reminders/models/reminder_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'voice_assistant.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create reminders table (PERMANENT)
    await db.execute('''
      CREATE TABLE reminders(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        dateTime TEXT NOT NULL,
        isCompleted INTEGER DEFAULT 0,
        repeatType TEXT,
        createdAt TEXT
      )
    ''');
    
    // Create user_profile table (PERMANENT - only voice features)
    await db.execute('''
      CREATE TABLE user_profile(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId TEXT UNIQUE,
        voiceFeatures TEXT,
        createdAt TEXT
      )
    ''');

     await db.execute('''
    CREATE TABLE users(
      id TEXT PRIMARY KEY,
      name TEXT,
      email TEXT,
      createdAt TEXT
    )
  ''');
  }

  // ========== REMINDERS (PERMANENT) ==========

  // Insert a reminder
  Future<int> insertReminder(ReminderModel reminder) async {
    final db = await database;
    return await db.insert('reminders', reminder.toJson());
  }

  // Get all reminders (with optional filter for active only)
  Future<List<ReminderModel>> getReminders({bool onlyActive = true}) async {
    final db = await database;
    String? where;
    if (onlyActive) {
      where = 'isCompleted = 0';
    }
    final result = await db.query(
      'reminders',
      where: where,
      orderBy: 'dateTime ASC',
    );
    return result.map((json) => ReminderModel.fromJson(json)).toList();
  }

  // Get a single reminder by ID
  Future<ReminderModel?> getReminder(String id) async {
    final db = await database;
    final result = await db.query(
      'reminders',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isNotEmpty) {
      return ReminderModel.fromJson(result.first);
    }
    return null;
  }

  // Update a reminder
  Future<int> updateReminder(ReminderModel reminder) async {
    final db = await database;
    return await db.update(
      'reminders',
      reminder.toJson(),
      where: 'id = ?',
      whereArgs: [reminder.id],
    );
  }

  // Delete a reminder
  Future<int> deleteReminder(String id) async {
    final db = await database;
    return await db.delete(
      'reminders',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Mark reminder as completed
  Future<int> markReminderCompleted(String id) async {
    final db = await database;
    return await db.rawUpdate(
      'UPDATE reminders SET isCompleted = 1 WHERE id = ?',
      [id],
    );
  }

  // Get pending reminders (not completed and future date)
  Future<List<ReminderModel>> getPendingReminders() async {
    final db = await database;
    final result = await db.query(
      'reminders',
      where: 'isCompleted = 0 AND dateTime > ?',
      whereArgs: [DateTime.now().toIso8601String()],
      orderBy: 'dateTime ASC',
    );
    return result.map((json) => ReminderModel.fromJson(json)).toList();
  }

  // ========== USER VOICE PROFILE (PERMANENT) ==========

  // Save user voice profile
  Future<void> saveUserVoiceProfile(String userId, Map<String, dynamic> voiceFeatures) async {
    final db = await database;
    await db.insert(
      'user_profile',
      {
        'userId': userId,
        'voiceFeatures': voiceFeatures.toString(),
        'createdAt': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Get user voice profile by userId
  Future<Map<String, dynamic>?> getUserVoiceProfile(String userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'user_profile',
      where: 'userId = ?',
      whereArgs: [userId],
    );
    if (maps.isNotEmpty) {
      return {
        'userId': maps[0]['userId'],
        'voiceFeatures': maps[0]['voiceFeatures'],
        'createdAt': maps[0]['createdAt'],
      };
    }
    return null;
  }

  // Check if user has voice profile
  Future<bool> hasVoiceProfile(String userId) async {
    final db = await database;
    final result = await db.query(
      'user_profile',
      where: 'userId = ?',
      whereArgs: [userId],
    );
    return result.isNotEmpty;
  }

  // Delete user voice profile
  Future<int> deleteUserVoiceProfile(String userId) async {
    final db = await database;
    return await db.delete(
      'user_profile',
      where: 'userId = ?',
      whereArgs: [userId],
    );
  }

  // ========== UTILITY METHODS ==========

  // Clear all data (useful for testing or when app is uninstalled)
  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('reminders');
    await db.delete('user_profile');
  }

  // Get database statistics
  Future<Map<String, int>> getStats() async {
    final db = await database;
    final remindersCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM reminders')
    ) ?? 0;
    final profilesCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM user_profile')
    ) ?? 0;
    
    return {
      'reminders': remindersCount,
      'profiles': profilesCount,
    };
  }
  Future<int> updateUser(UserModel user) async {
  final db = await database;
  return await db.update(
    'users',
    user.toJson(),
    where: 'id = ?',
    whereArgs: [user.id],
  );
}

  Future<void> insertUser(UserModel user) async {
  final db = await database;
  await db.insert(
    'users',
    user.toJson(),
    conflictAlgorithm: ConflictAlgorithm.replace,
  );
}

Future<List<UserModel>> getUsers() async {
  final db = await database;
  final result = await db.query('users', orderBy: 'name ASC');
  return result.map((json) => UserModel.fromJson(json)).toList();
}

Future<UserModel?> getUser(String id) async {
  final db = await database;
  final result = await db.query(
    'users',
    where: 'id = ?',
    whereArgs: [id],
  );
  
  if (result.isNotEmpty) {
    return UserModel.fromJson(result.first);
  }
  return null;
}


Future<int> deleteUser(String id) async {
  final db = await database;
  return await db.delete(
    'users',
    where: 'id = ?',
    whereArgs: [id],
  );
}
}