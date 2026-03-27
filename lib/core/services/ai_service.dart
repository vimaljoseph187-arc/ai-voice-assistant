import 'dart:math';
import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

class AIService {
  static String getResponse(String query, {String? context}) {
    final lowerQuery = query.toLowerCase().trim();

    // Check quick responses
    for (var entry in AppConstants.quickResponses.entries) {
      if (lowerQuery.contains(entry.key)) {
        return entry.value;
      }
    }

    // Check for time
    if (lowerQuery.contains('time')) {
      return 'The current time is ${DateFormat('h:mm a').format(DateTime.now())}.';
    }

    // Check for date
    if (lowerQuery.contains('date') || lowerQuery.contains('today')) {
      return "Today's date is ${DateFormat('EEEE, MMMM d, y').format(DateTime.now())}.";
    }

    // Check for jokes
    if (lowerQuery.contains('joke')) {
      final random = Random().nextInt(AppConstants.jokes.length);
      return AppConstants.jokes[random];
    }

    // Check for fun facts
    if (lowerQuery.contains('fun fact')) {
      final random = Random().nextInt(AppConstants.funFacts.length);
      return 'Here\'s a fun fact: ${AppConstants.funFacts[random]}';
    }

    // Check for weather
    if (lowerQuery.contains('weather')) {
      return "I can help with weather! Please tell me which city.";
    }

    // Check for navigation
    if (lowerQuery.contains('navigate') || lowerQuery.contains('directions')) {
      return "I'll help you with directions. Please tell me your destination.";
    }

    // Check for app opening
    if (lowerQuery.contains('open')) {
      return "Which app would you like me to open?";
    }

    // Check for reminders
    if (lowerQuery.contains('remind')) {
      return "I'll help you set a reminder. What would you like to be reminded about?";
    }

    // Default responses
    final defaultResponses = [
      "I understand. Tell me more.",
      "How can I help you with that?",
      "Interesting! What else would you like to know?",
      "I'm here to help. What can I do for you?",
      "You can ask me to open apps, set reminders, or just chat!",
    ];

    return defaultResponses[Random().nextInt(defaultResponses.length)];
  }

  static String extractIntent(String query) {
    final lowerQuery = query.toLowerCase();

    if (lowerQuery.contains('open')) return 'open_app';
    if (lowerQuery.contains('remind')) return 'set_reminder';
    if (lowerQuery.contains('call')) return 'make_call';
    if (lowerQuery.contains('message') || lowerQuery.contains('whatsapp')) return 'send_message';
    if (lowerQuery.contains('navigate') || lowerQuery.contains('directions')) return 'navigate';
    if (lowerQuery.contains('weather')) return 'weather';
    if (lowerQuery.contains('time')) return 'time';
    if (lowerQuery.contains('date')) return 'date';
    if (lowerQuery.contains('joke')) return 'joke';
    if (lowerQuery.contains('fact')) return 'fact';
    
    return 'conversation';
  }
}