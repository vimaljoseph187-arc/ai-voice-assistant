// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:speech_to_text/speech_recognition_result.dart' as stt ;
// import 'package:speech_to_text/speech_to_text.dart' as stt;
// import 'package:flutter_tts/flutter_tts.dart';
// import '../../../core/services/simple_wake_word_service.dart';
// import '../../../core/services/ai_service.dart';
// import '../../phone_control/services/app_launcher.dart';

// class HomeController extends ChangeNotifier {
//   final stt.SpeechToText _speech = stt.SpeechToText();
//   final FlutterTts _tts = FlutterTts();
//   final SimpleWakeWordService _wakeWordService = SimpleWakeWordService();
  
//   bool _isListening = false;
//   bool _isSpeaking = false;
//   bool _wakeWordEnabled = true;
//   bool _wakeWordDetected = false;
//   String _lastResponse = '';

//   bool get isListening => _isListening;
//   bool get isSpeaking => _isSpeaking;
//   bool get wakeWordEnabled => _wakeWordEnabled;
//   bool get wakeWordDetected => _wakeWordDetected;
//   String get lastResponse => _lastResponse;

//   HomeController() {
//     _init();
//     _initWakeWord();
//   }

//   Future<void> _init() async {
//     await _tts.setLanguage('en-US');
//     await _tts.setPitch(1.0);
//     await _tts.setSpeechRate(0.5);
//   }

//   Future<void> _initWakeWord() async {
//     await _wakeWordService.initialize();
    
//     _wakeWordService.onWakeWordDetected(() async {
//       _wakeWordDetected = true;
//       notifyListeners();

//       await _tts.speak('Yes, how can I help?');

//       Future.delayed(const Duration(milliseconds: 500), () {
//         startListening();
//       });

//       Future.delayed(const Duration(seconds: 3), () {
//         _wakeWordDetected = false;
//         notifyListeners();
//       });
//     });

//     if (_wakeWordEnabled) {
//        _wakeWordService.startListening(() {});
//     }
//   }

//   Future<void> startListening() async {
//     if (_isListening) return;

//     bool available = await _speech.initialize(
//       onError: (error) => print('Speech error: $error'),
//       onStatus: (status) => _handleStatus(status),
//     );

//     if (available) {
//       _isListening = true;
//       notifyListeners();

//       _speech.listen(
//         onResult: (result) => _handleSpeechResult(result),
//         listenFor: const Duration(seconds: 10),
//         pauseFor: const Duration(seconds: 3),
//         partialResults: true,
//       );
//     }
//   }

//   void _handleSpeechResult(stt.SpeechRecognitionResult result) {
//     if (result.finalResult) {
//       _isListening = false;
//       notifyListeners();
//       _processCommand(result.recognizedWords);
//     }
//   }

//   Future<void> _processCommand(String command) async {
//     _isSpeaking = true;
//     notifyListeners();

//     String response;
    
//     if (command.toLowerCase().contains('open')) {
//       final appName = _extractAppName(command);
//       if (appName != null) {
//         final opened = await AppLauncher.openApp(appName);
//         response = opened 
//             ? 'Opening $appName' 
//             : "I couldn't find $appName";
//       } else {
//         response = "What app would you like to open?";
//       }
//     }
//     else if (command.toLowerCase().contains('remind me')) {
//       response = "I'll set a reminder for you";
//     }
//     else if (command.toLowerCase().contains('time')) {
//       final now = DateTime.now();
//       response = 'The current time is ${_formatTime(now)}';
//     }
//     else if (command.toLowerCase().contains('date')) {
//       final now = DateTime.now();
//       response = "Today's date is ${_formatDate(now)}";
//     }
//     else {
//       response = await AIService.getResponse(command);
//     }

//     _lastResponse = response;
//     await _tts.speak(response);

//     _isSpeaking = false;
//     notifyListeners();
//   }

//   String? _extractAppName(String command) {
//     final patterns = [
//       RegExp(r'open\s+(\w+)'),
//       RegExp(r'launch\s+(\w+)'),
//     ];

//     for (final pattern in patterns) {
//       final match = pattern.firstMatch(command.toLowerCase());
//       if (match != null) {
//         return match.group(1);
//       }
//     }
//     return null;
//   }

//   String _formatTime(DateTime time) {
//     final hour = time.hour > 12 ? time.hour - 12 : time.hour;
//     final minute = time.minute.toString().padLeft(2, '0');
//     final ampm = time.hour >= 12 ? 'PM' : 'AM';
//     return '$hour:$minute $ampm';
//   }

//   String _formatDate(DateTime date) {
//     const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
//     return '${months[date.month - 1]} ${date.day}, ${date.year}';
//   }

//   void _handleStatus(String status) {
//     print('Speech status: $status');
//     if (status == 'done') {
//       _isListening = false;
//       notifyListeners();
//     }
//   }

//   void stopListening() {
//     _speech.stop();
//     _isListening = false;
//     notifyListeners();
//   }

//   Future<void> toggleWakeWord() async {
//     _wakeWordEnabled = !_wakeWordEnabled;
//     if (_wakeWordEnabled) {
//       _wakeWordService.startListening(() {});
//     } else {
//        _wakeWordService.stopListening();
//     }
//     notifyListeners();
//   }

//   @override
//   void dispose() {
//     _speech.stop();
//     _tts.stop();
//     _wakeWordService.dispose();
//     super.dispose();
//   }
// }



// lib/features/home/controllers/home_controller.dart
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_recognition_result.dart' as stt;
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:voice_assistant/core/services/ai_service.dart';
import 'package:voice_assistant/core/services/simple_wake_word_service.dart';
import 'package:voice_assistant/core/utils/intent_classifier.dart';
// import '../../core/services/simple_wake_word_service.dart';
// import '../../core/services/ai_service.dart';
// import '../../core/utils/intent_classifier.dart';

class HomeController extends ChangeNotifier {
  bool _isListening = false;
  bool _isAssistantActive = false;
  String _lastCommand = '';
  String _responseText = '';
  
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();
  final SimpleWakeWordService _wakeWordService = SimpleWakeWordService();
  final AIService _aiService = AIService();
  final IntentClassifier _intentClassifier = IntentClassifier();

  bool get isListening => _isListening;
  bool get isAssistantActive => _isAssistantActive;
  String get lastCommand => _lastCommand;
  String get responseText => _responseText;

  HomeController() {
    initTts();
  }

  Future<void> initTts() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.5);
  }

  // Start assistant manually (called from UI)
  Future<void> startAssistant() async {
    if (_isAssistantActive) return;
    
    _isAssistantActive = true;
    notifyListeners();
    
    // Start wake word detection
    await _wakeWordService.initialize();
    _wakeWordService.startListening(_onWakeWordDetected);
    
    _speak('Voice assistant activated');
  }

  // Stop assistant manually (called from UI)
  Future<void> stopAssistant() async {
    _isAssistantActive = false;
    _isListening = false;
    _wakeWordService.stopListening();
    notifyListeners();
    
    _speak('Voice assistant deactivated');
  }

  void _onWakeWordDetected() {
    if (!_isAssistantActive) return;
    
    _speak('Yes, I\'m listening');
    _startListening();
  }

  Future<void> _startListening() async {
    if (_isListening) return;
    
    bool available = await _speech.initialize();
    if (available) {
      _isListening = true;
      notifyListeners();
      
      _speech.listen(
        onResult: (result) => _onSpeechResult(result),
        listenFor: Duration(seconds: 5),
        pauseFor: Duration(seconds: 3),
        onSoundLevelChange: (level) {},
      );
    }
  }

  Future<void> _onSpeechResult(stt.SpeechRecognitionResult result) async {
    if (result.finalResult) {
      _isListening = false;
      _lastCommand = result.recognizedWords;
      notifyListeners();
      
      // Process the command
      await _processCommand(_lastCommand);
    }
  }

  Future<void> _processCommand(String command) async {
    // Show typing indicator
    _responseText = '...';
    notifyListeners();
    
    // Get AI response
    String response = await AIService.getResponse(command);
    _responseText = response;
    notifyListeners();
    
    // Speak response
    _speak(response);
  }

  Future<void> _speak(String text) async {
    await _tts.speak(text);
  }

  @override
  void dispose() {
    _wakeWordService.stopListening();
    _speech.stop();
    _tts.stop();
    super.dispose();
  }
}