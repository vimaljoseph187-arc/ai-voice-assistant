// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'core/services/background_service.dart';
// import 'core/services/simple_wake_word_service.dart';
// import 'core/services/location_service.dart';
// import 'features/home/views/home_page.dart';
// import 'features/chat/views/chat_page.dart';
// import 'features/auth/views/voice_profile_page.dart';
// import 'features/settings/views/settings_page.dart';
// import 'features/reminders/views/reminders_page.dart';
// import 'features/maps/views/maps_page.dart';
// import 'features/home/controllers/home_controller.dart';
// import 'features/chat/controllers/chat_controller.dart';
// import 'features/auth/controllers/voice_auth_controller.dart';
// import 'features/reminders/controllers/reminder_controller.dart';
// import 'features/maps/controllers/maps_controller.dart';
// import 'di/service_locator.dart';

// // Global notification plugin instance
// final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = 
//     FlutterLocalNotificationsPlugin();

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();

//   // Initialize notifications
//   await _initializeNotifications();

//   // Initialize background service
//   await BackgroundService.initialize();

//   // Run app immediately
//   runApp(const MyApp());

//   // Initialize background services
//   _initializeInBackground();
// }

// Future<void> _initializeNotifications() async {
//   // Android initialization
//   const AndroidInitializationSettings androidSettings = 
//       AndroidInitializationSettings('@mipmap/ic_launcher');
  
//   // iOS initialization
//   const DarwinInitializationSettings iosSettings = 
//       DarwinInitializationSettings();
  
//   // Combined settings
//   const InitializationSettings initSettings = InitializationSettings(
//     android: androidSettings,
//     iOS: iosSettings,
//   );

//   // Initialize plugin
//   await flutterLocalNotificationsPlugin.initialize(
//     initSettings,
//     onDidReceiveNotificationResponse: (NotificationResponse response) async {
//       debugPrint('Notification tapped: ${response.payload}');
//       // Handle navigation based on notification type
//       if (response.payload == 'reminder') {
//         // Navigate to reminders page
//       }
//     },
//   );

//   // Create notification channels for Android
//   await _createNotificationChannels();
// }

// Future<void> _createNotificationChannels() async {
//   final androidPlugin = flutterLocalNotificationsPlugin
//       .resolvePlatformSpecificImplementation<
//           AndroidFlutterLocalNotificationsPlugin>();

//   if (androidPlugin != null) {
//     // Reminder channel
//     const reminderChannel = AndroidNotificationChannel(
//       'reminder_channel',
//       'Reminders',
//       description: 'Reminder notifications',
//       importance: Importance.high,
//       playSound: true,
//       enableVibration: true,
//     );

//     // Wake word channel
//     const wakeWordChannel = AndroidNotificationChannel(
//       'wake_word_channel',
//       'Wake Word',
//       description: 'Wake word detection status',
//       importance: Importance.low,
//       playSound: false,
//       enableVibration: false,
//     );

//     await androidPlugin.createNotificationChannel(reminderChannel);
//     await androidPlugin.createNotificationChannel(wakeWordChannel);
//   }
// }

// void _initializeInBackground() async {
//   await setupServiceLocator();
//   final wakeWordService = SimpleWakeWordService();
//   await wakeWordService.initialize();
//   wakeWordService.startListening(() {});
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MultiProvider(
//       providers: [
//         ChangeNotifierProvider(create: (_) => HomeController()),
//         ChangeNotifierProvider(create: (_) => ChatController()),
//         ChangeNotifierProvider(create: (_) => VoiceAuthController()),
//         ChangeNotifierProvider(create: (_) => ReminderController()),
//         ChangeNotifierProvider(create: (_) => MapsController()),
//       ],
//       child: MaterialApp(
//         title: 'Voice Assistant',
//         debugShowCheckedModeBanner: false,
//         theme: ThemeData(
//           primarySwatch: Colors.blue,
//           useMaterial3: true,
//           fontFamily: GoogleFonts.poppins().fontFamily,
//         ),
//         initialRoute: '/',
//         routes: {
//           '/': (context) => const HomePage(),
//           '/chat': (context) => const ChatPage(),
//           '/profiles': (context) => const VoiceProfilePage(),
//           '/reminders': (context) => const RemindersPage(),
//           '/maps': (context) => const MapsView(),
//           '/settings': (context) => const SettingsPage(),
//         },
//       ),
//     );
//   }
// }



// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'core/services/simple_wake_word_service.dart';
import 'core/services/background_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/location_service.dart';
import 'features/home/views/home_page.dart';
import 'features/chat/views/chat_page.dart';
import 'features/auth/views/voice_profile_page.dart';
import 'features/reminders/views/reminders_page.dart';
import 'features/maps/views/maps_page.dart';
import 'features/settings/views/settings_page.dart';
import 'features/home/controllers/home_controller.dart';
import 'features/chat/controllers/chat_controller.dart';
import 'features/auth/controllers/voice_auth_controller.dart';
import 'features/reminders/controllers/reminder_controller.dart';
import 'features/maps/controllers/maps_controller.dart';
import 'features/settings/controllers/settings_controller.dart';
import 'di/service_locator.dart';

// Create secure storage for permanent storage
final secureStorage = FlutterSecureStorage();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services (but NOT wake word - that starts manually)
  await NotificationService().initialize();
  await BackgroundService.initialize();
  await setupServiceLocator();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HomeController()),
        ChangeNotifierProvider(create: (_) => ChatController()),
        ChangeNotifierProvider(create: (_) => VoiceAuthController()),
        ChangeNotifierProvider(create: (_) => ReminderController()),
        ChangeNotifierProvider(create: (_) => MapsController()),
        ChangeNotifierProvider(create: (_) => SettingsController()),
      ],
      child: MaterialApp(
        title: 'Voice Assistant',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
          fontFamily: GoogleFonts.poppins().fontFamily,
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const HomePage(),
          '/chat': (context) => const ChatPage(),
          '/profiles': (context) => const VoiceProfilePage(),
          '/reminders': (context) => const RemindersPage(),
          '/maps': (context) => const MapsView(),
          '/settings': (context) => const SettingsPage(),
        },
      ),
    );
  }
}