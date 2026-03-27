import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterTts _tts = FlutterTts();
  final FlutterLocalNotificationsPlugin _notifications = 
      FlutterLocalNotificationsPlugin();
  
  static const String _reminderChannelId = 'reminder_channel';
  static const String _reminderChannelName = 'Reminders';
  static const String _reminderChannelDescription = 'Channel for reminder notifications';
  
  static const String _wakeWordChannelId = 'wake_word_channel';
  static const String _wakeWordChannelName = 'Wake Word Detection';
  static const String _wakeWordChannelDescription = 'Channel for wake word detection status';

  Future<void> initialize() async {
    // Initialize timezone
    tz.initializeTimeZones();
    
    // Initialize TTS
    await _tts.setLanguage('en-US');
    
    // Initialize notifications
    const AndroidInitializationSettings androidSettings = 
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const DarwinInitializationSettings iosSettings = 
        DarwinInitializationSettings();
    
    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    
    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        // Handle notification tap
        debugPrint('Notification tapped: ${response.payload}');
      },
    );
    
    // Create notification channels
    await _createNotificationChannels();
  }

  Future<void> _createNotificationChannels() async {
    // For Android - create channels with correct parameters
    const androidReminderChannel = AndroidNotificationChannel(
      _reminderChannelId,
      _reminderChannelName,
      description: _reminderChannelDescription,
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    const androidWakeWordChannel = AndroidNotificationChannel(
      _wakeWordChannelId,
      _wakeWordChannelName,
      description: _wakeWordChannelDescription,
      importance: Importance.low,
      playSound: false,
      enableVibration: false,
    );

    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    
    await androidPlugin?.createNotificationChannel(androidReminderChannel);
    await androidPlugin?.createNotificationChannel(androidWakeWordChannel);
  }

  Future<void> showReminder({
    required String title,
    required String body,
    required DateTime scheduledTime,
    bool speakAloud = true,
  }) async {
    final int id = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    // Schedule notification
    await _notifications.zonedSchedule(
      id,
      '🔔 $title',
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      NotificationDetails(
        android: AndroidNotificationDetails(
          _reminderChannelId,
          _reminderChannelName,
          channelDescription: _reminderChannelDescription,
          importance: Importance.high,
          priority: Priority.high, // This is correct - priority is in AndroidNotificationDetails
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );

    // Schedule voice announcement if enabled
    if (speakAloud) {
      _scheduleVoiceAnnouncement(title, body, scheduledTime);
    }
  }

  void _scheduleVoiceAnnouncement(String title, String body, DateTime time) {
    final now = DateTime.now();
    final delay = time.difference(now);

    if (delay.isNegative) return;

    Timer(delay, () {
      _tts.speak('Reminder: $title. $body');
    });
  }

  Future<void> showWakeWordNotification() async {
    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      'Voice Assistant',
      'Listening for "Hey Assistant"...',
      NotificationDetails(
        android: AndroidNotificationDetails(
          _wakeWordChannelId,
          _wakeWordChannelName,
          channelDescription: _wakeWordChannelDescription,
          importance: Importance.low,
          priority: Priority.low,
          icon: '@mipmap/ic_launcher',
          ongoing: true, // Makes it a persistent notification
        ),
      ),
    );
  }

  Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }

  Future<void> cancel(int id) async {
    await _notifications.cancel(id);
  }
}