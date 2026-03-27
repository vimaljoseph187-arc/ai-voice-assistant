import 'dart:async';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_recognition_result.dart' as stt;
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import '../../../core/services/ai_service.dart';
import '../../../core/services/grammar_service.dart';
import '../../../core/utils/intent_classifier.dart';
import '../../../core/constants/app_constants.dart';
import '../../phone_control/controllers/phone_controller.dart';
import '../../reminders/controllers/reminder_controller.dart';
import '../../maps/controllers/maps_controller.dart';

enum ListeningMode { idle, listening, processing, speaking }

class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final bool isCorrected;
  final String? originalText;
  final bool isVoiceMessage;

  ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isCorrected = false,
    this.originalText,
    this.isVoiceMessage = false,
  });
}

class ChatController extends ChangeNotifier {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();
  final IntentClassifier _intentClassifier = IntentClassifier();
  final PhoneController _phoneController = PhoneController();
  final ReminderController _reminderController = ReminderController();
  final MapsController _mapsController = MapsController();
  
  List<ChatMessage> _messages = [];
  ListeningMode _mode = ListeningMode.idle;
  bool _autoCorrect = true;
  bool _enhanceMessages = true;
  bool _continuousMode = false;
  
  Timer? _listeningTimer;
  static const int _silenceTimeout = 3;

  // Getters
  List<ChatMessage> get messages => List.unmodifiable(_messages);
  ListeningMode get mode => _mode;
  bool get isListening => _mode == ListeningMode.listening;
  bool get isProcessing => _mode == ListeningMode.processing;
  bool get isSpeaking => _mode == ListeningMode.speaking;
  bool get autoCorrect => _autoCorrect;
  bool get enhanceMessages => _enhanceMessages;
  bool get continuousMode => _continuousMode;

  ChatController() {
    _init();
  }

  Future<void> _init() async {
    await _initTTS();
    await _initSpeech();
  }

  Future<void> _initTTS() async {
    await _tts.setLanguage('en-US');
    await _tts.setPitch(1.0);
    await _tts.setSpeechRate(0.5);
    
    _tts.setCompletionHandler(() {
      _mode = ListeningMode.idle;
      if (_continuousMode) {
        _startContinuousListening();
      }
      notifyListeners();
    });
    
    _tts.setErrorHandler((error) {
      print('TTS Error: $error');
      _mode = ListeningMode.idle;
      notifyListeners();
    });
  }

  Future<void> _initSpeech() async {
    await _speech.initialize(
      onError: (error) => print('Speech error: $error'),
      onStatus: (status) => _handleSpeechStatus(status),
    );
  }

  void _handleSpeechStatus(String status) {
    print('Speech status: $status');
    if (status == 'done' && _mode == ListeningMode.listening) {
      _mode = ListeningMode.idle;
      if (_continuousMode) {
        _startContinuousListening();
      }
      notifyListeners();
    }
  }

  void _startContinuousListening() {
    Future.delayed(const Duration(milliseconds: 500), () {
      if (_continuousMode && _mode == ListeningMode.idle) {
        startListening();
      }
    });
  }

  Future<void> startListening() async {
    if (_mode == ListeningMode.listening) return;

    bool available = await _speech.initialize(
      onError: (error) => print('Speech error: $error'),
      onStatus: (status) => _handleSpeechStatus(status),
    );

    if (available) {
      _mode = ListeningMode.listening;
      notifyListeners();

      // Reset silence timer
      _listeningTimer?.cancel();
      _listeningTimer = Timer(const Duration(seconds: _silenceTimeout), () {
        if (_mode == ListeningMode.listening) {
          print('⏰ Silence timeout - stopping');
          stopListening();
        }
      });

      _speech.listen(
        onResult: (result) => _handleSpeechResult(result),
        listenFor: const Duration(seconds: 10),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        listenMode: stt.ListenMode.dictation,
      );
    }
  }

  void _handleSpeechResult(stt.SpeechRecognitionResult result) {
    // Reset silence timer
    _listeningTimer?.cancel();
    _listeningTimer = Timer(const Duration(seconds: _silenceTimeout), () {
      if (_mode == ListeningMode.listening) {
        stopListening();
      }
    });

    if (result.finalResult) {
      _listeningTimer?.cancel();
      _mode = ListeningMode.processing;
      notifyListeners();

      final userMessage = result.recognizedWords;
      
      // Add user message
      _addMessage(ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        text: userMessage,
        isUser: true,
        timestamp: DateTime.now(),
        isVoiceMessage: true,
      ));

      _processMessage(userMessage);
    }
  }

  Future<void> _processMessage(String message) async {
    String processedMessage = message;
    String? originalText;

    // Auto-correct grammar
    if (_autoCorrect) {
      final corrected = await GrammarService.checkGrammar(message);
      if (corrected != message) {
        processedMessage = corrected;
        originalText = message;
      }
    }

    // Enhance message
    if (_enhanceMessages) {
      processedMessage = GrammarService.enhanceMessage(processedMessage);
    }

    // Classify intent
    final intent = _intentClassifier.classifyIntent(processedMessage);
    
    String response;
    
    switch (intent.type) {
      case IntentType.openApp:
        final appName = intent.parameters['app'] ?? '';
        final opened = await _phoneController.executeCommand('open_app', {'app': appName});
        response = opened.contains('Opening') ? opened : "I couldn't find $appName";
        break;

      case IntentType.sendMessage:
        final contact = intent.parameters['contact'] ?? '';
        final msg = intent.parameters['message'] ?? '';
        final result = await _phoneController.executeCommand(
          'send_whatsapp', 
          {'contact': contact, 'message': msg}
        );
        response = result;
        break;

      case IntentType.makeCall:
        final contact = intent.parameters['contact'] ?? '';
        response = await _phoneController.executeCommand('make_call', {'number': contact});
        break;

      case IntentType.setReminder:
        final task = intent.parameters['task'] ?? '';
        final time = intent.parameters['time'] ?? '';
        response = "I'll remind you to $task at $time";
        // Add to reminders
        break;

      case IntentType.navigate:
        final destination = intent.parameters['destination'] ?? '';
        await _mapsController.navigateTo(destination);
        response = "Opening maps to $destination";
        break;

      case IntentType.weather:
        final city = intent.parameters['city'] ?? '';
        response = city.isNotEmpty 
            ? "Getting weather for $city"
            : "Please tell me which city";
        break;

      case IntentType.time:
        response = AIService.getResponse("time");
        break;

      case IntentType.date:
        response = AIService.getResponse("date");
        break;

      case IntentType.joke:
        response = AIService.getResponse("tell me a joke");
        break;

      case IntentType.fact:
        response = AIService.getResponse("tell me a fun fact");
        break;

      case IntentType.deviceControl:
        final action = intent.parameters['action'] as Map<String, dynamic>? ?? {};
        response = await _phoneController.executeCommand(
          action['device'] ?? '',
          {'enable': action['state']}
        );
        break;

      default:
        response = AIService.getResponse(processedMessage);
    }

    // Add assistant response
    _addMessage(ChatMessage(
      id: 'resp_${DateTime.now().millisecondsSinceEpoch}',
      text: response,
      isUser: false,
      timestamp: DateTime.now(),
      isCorrected: originalText != null,
      originalText: originalText,
    ));

    // Speak response
    _mode = ListeningMode.speaking;
    notifyListeners();
    await _tts.speak(response);
  }

  void _addMessage(ChatMessage message) {
    _messages.add(message);
    notifyListeners();
  }

  void sendTextMessage(String text) {
    if (text.trim().isEmpty) return;

    _addMessage(ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    ));

    _processMessage(text);
  }

  void stopListening() {
    _speech.stop();
    _listeningTimer?.cancel();
    _mode = ListeningMode.idle;
    notifyListeners();
  }

  void toggleContinuousMode() {
    _continuousMode = !_continuousMode;
    if (_continuousMode) {
      _startContinuousListening();
    } else {
      stopListening();
    }
    notifyListeners();
  }

  void toggleAutoCorrect(bool value) {
    _autoCorrect = value;
    notifyListeners();
  }

  void toggleEnhanceMessages(bool value) {
    _enhanceMessages = value;
    notifyListeners();
  }

  void clearChat() {
    _messages.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _speech.stop();
    _tts.stop();
    _listeningTimer?.cancel();
    super.dispose();
  }
}