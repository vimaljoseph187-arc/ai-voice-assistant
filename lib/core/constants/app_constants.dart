class AppConstants {
  // Wake words
  static const List<String> wakeWords = [
    'hey assistant',
    'hey sparrow',
    'okay assistant',
    'hello assistant',
  ];

  // Database
  static const String dbName = 'voice_assistant.db';
  static const int dbVersion = 1;

  // Notification Channels
  static const String notificationChannelId = 'voice_assistant_channel';
  static const String reminderChannelId = 'reminder_channel';
  static const String wakeWordChannelId = 'wake_word_channel';

  // Shared Preferences Keys
  static const String prefWakeWordEnabled = 'wake_word_enabled';
  static const String prefVoiceFeedbackEnabled = 'voice_feedback_enabled';
  static const String prefReminderNotifications = 'reminder_notifications';
  static const String prefVoiceAnnouncements = 'voice_announcements';
  static const String prefLocationEnabled = 'location_enabled';
  static const String prefSpeechRate = 'speech_rate';
  static const String prefSpeechPitch = 'speech_pitch';

  // Reminder repeat types
  static const List<String> repeatTypes = ['none', 'daily', 'weekly', 'monthly'];

  // Timeouts
  static const Duration listeningTimeout = Duration(seconds: 10);
  static const Duration wakeWordTimeout = Duration(seconds: 5);

  // Local AI Responses
  static const Map<String, String> quickResponses = {
    'hello': 'Hello! How can I help you today?',
    'hi': 'Hi there! What can I do for you?',
    'how are you': 'I\'m doing great! Ready to assist you.',
    'what is your name': 'I\'m your personal voice assistant!',
    'who are you': 'I\'m your AI voice assistant, here to help!',
    'thank you': 'You\'re welcome! Happy to help!',
    'thanks': 'My pleasure!',
    'good morning': 'Good morning! Hope you have a wonderful day!',
    'good afternoon': 'Good afternoon! How can I assist you?',
    'good evening': 'Good evening! What would you like to know?',
    'good night': 'Good night! Sleep well!',
  };

  // Jokes database
  static const List<String> jokes = [
    'Why do programmers prefer dark mode? Because light attracts bugs!',
    'Why did the scarecrow win an award? Because he was outstanding in his field!',
    'What do you call a fake noodle? An impasta!',
    'Why don\'t scientists trust atoms? Because they make up everything!',
    'What do you call a bear with no teeth? A gummy bear!',
    'Why did the math book look sad? Because it had too many problems!',
  ];

  // Fun facts
  static const List<String> funFacts = [
    'Honey never spoils. Archaeologists found 3000-year-old honey in Egyptian tombs!',
    'A day on Venus is longer than a year on Venus.',
    'Octopuses have three hearts and blue blood.',
    'Bananas are berries, but strawberries are not.',
    'The Eiffel Tower can be 15 cm taller during summer.',
    'Your brain is constantly eating itself to clean up dead cells.',
  ];
}