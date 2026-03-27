import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_background_service_android/flutter_background_service_android.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'simple_wake_word_service.dart';
import 'notification_service.dart';
import '../constants/app_constants.dart';

class BackgroundService {
  static final FlutterLocalNotificationsPlugin _notifications = 
      FlutterLocalNotificationsPlugin();
  
  static bool _isRunning = false;
  static final SimpleWakeWordService _wakeWordService = SimpleWakeWordService();
  static final NotificationService _notificationService = NotificationService();

  static Future<void> initialize() async {
    if (_isRunning) return;

    final service = FlutterBackgroundService();

    // Initialize local notifications
    const AndroidInitializationSettings androidSettings = 
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings = 
        DarwinInitializationSettings();
    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(initSettings);

    // Create notification channel
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      AppConstants.notificationChannelId,
      'Voice Assistant Service',
      description: 'Background service for voice assistant',
      importance: Importance.low,
      playSound: false,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: true,
        isForegroundMode: true,
        notificationChannelId: AppConstants.notificationChannelId,
        initialNotificationTitle: 'Voice Assistant',
        initialNotificationContent: 'Listening for "Hey Assistant"...',
        foregroundServiceNotificationId: 888,
        autoStartOnBoot: true,
      ),
      iosConfiguration: IosConfiguration(
        autoStart: true,
        onForeground: onStart,
        onBackground: onIosBackground,
      ),
    );

    service.startService();
    _isRunning = true;
    print('✅ Background service started');
  }

  @pragma('vm:entry-point')
  static void onStart(ServiceInstance service) async {
    if (service is AndroidServiceInstance) {
      service.on('stopService').listen((event) {
        service.stopSelf();
        _isRunning = false;
        print('🛑 Background service stopped');
      });
    }

    print('🚀 Background service onStart executed');

    // Initialize services
    try {
      await _wakeWordService.initialize();
      await _notificationService.initialize();
      print('✅ Services initialized in background');
    } catch (e) {
      print('❌ Failed to initialize services: $e');
    }

    // Load preferences
    final prefs = await SharedPreferences.getInstance();
    final wakeWordEnabled = prefs.getBool('wake_word_enabled') ?? true;

    if (wakeWordEnabled) {
      // Start wake word detection
      _wakeWordService.onWakeWordDetected(() {
        print('🎤 Wake word detected in background!');
        service.invoke('wakeWordDetected');
        
        // Show notification
        _showNotification(
          'Wake word detected!',
          'Listening for command...',
        );
      });

       _wakeWordService.startListening(() {});
      print('👂 Wake word listening started in background');
    }

    // Update notification periodically
    Timer.periodic(const Duration(minutes: 1), (timer) async {
      if (service is AndroidServiceInstance) {
        service.setForegroundNotificationInfo(
          title: 'Voice Assistant',
          content: 'Listening for "Hey Assistant"...',
        );
      }
    });
  }

  static Future<void> _showNotification(String title, String body) async {
    try {
      await _notifications.show(
        888,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            AppConstants.notificationChannelId,
            'Voice Assistant Service',
            importance: Importance.low,
            priority: Priority.low,
            icon: 'ic_bg_service_small',
          ),
          iOS: DarwinNotificationDetails(),
        ),
      );
    } catch (e) {
      print('❌ Failed to show notification: $e');
    }
  }

  @pragma('vm:entry-point')
  static Future<bool> onIosBackground(ServiceInstance service) async {
    WidgetsFlutterBinding.ensureInitialized();
    print('📱 iOS background task started');
    return true;
  }

  static Future<void> stopService() async {
    try {
      final service = FlutterBackgroundService();
      service.invoke('stopService');
       _wakeWordService.dispose();
      _isRunning = false;
      print('✅ Background service stopped');
    } catch (e) {
      print('❌ Error stopping service: $e');
    }
  }

  static bool isRunning() => _isRunning;

  static Future<void> restartService() async {
    await stopService();
    await Future.delayed(const Duration(seconds: 1));
    await initialize();
  }
}