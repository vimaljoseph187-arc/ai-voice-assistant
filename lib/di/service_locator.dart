import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/local/database_helper.dart';
import '../data/local/secure_storage.dart';
import '../data/repositories/reminder_repository.dart';
import '../data/repositories/user_repository.dart';
import '../core/services/simple_wake_word_service.dart'; // Updated import
import '../core/services/notification_service.dart';
import '../core/services/location_service.dart';
import '../features/home/controllers/home_controller.dart';
import '../features/chat/controllers/chat_controller.dart';
import '../features/auth/controllers/voice_auth_controller.dart';
import '../features/reminders/controllers/reminder_controller.dart';
import '../features/maps/controllers/maps_controller.dart';
import '../features/settings/controllers/settings_controller.dart';
import '../features/phone_control/controllers/phone_controller.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupServiceLocator() async {
  // Core Services
  getIt.registerLazySingleton<SimpleWakeWordService>(() => SimpleWakeWordService()); // Updated
  getIt.registerLazySingleton<NotificationService>(() => NotificationService());
  getIt.registerLazySingleton<LocationService>(() => LocationService());

  // Database and Storage
  final sharedPrefs = await SharedPreferences.getInstance();
  getIt.registerLazySingleton<SharedPreferences>(() => sharedPrefs);
  getIt.registerLazySingleton<DatabaseHelper>(() => DatabaseHelper());
  getIt.registerLazySingleton<SecureStorage>(() => SecureStorage());

  // Repositories
  getIt.registerLazySingleton<ReminderRepository>(() => ReminderRepository());
  getIt.registerLazySingleton<UserRepository>(() => UserRepository());

  // Controllers
  getIt.registerFactory<HomeController>(() => HomeController());
  getIt.registerFactory<ChatController>(() => ChatController());
  getIt.registerFactory<VoiceAuthController>(() => VoiceAuthController());
  getIt.registerFactory<ReminderController>(() => ReminderController());
  getIt.registerFactory<MapsController>(() => MapsController());
  getIt.registerFactory<SettingsController>(() => SettingsController());
  getIt.registerFactory<PhoneController>(() => PhoneController());

  // Initialize services
  await getIt<SimpleWakeWordService>().initialize(); // Updated
  await getIt<NotificationService>().initialize();
  
  print('✅ Service locator setup complete');
}