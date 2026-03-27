import 'dart:async';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_recognition_result.dart' as stt;
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';
import '../constants/app_constants.dart';

class SimpleWakeWordService {
  static final SimpleWakeWordService _instance = SimpleWakeWordService._internal();
  factory SimpleWakeWordService() => _instance;
  SimpleWakeWordService._internal();

  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  bool _isInitialized = false;
  VoidCallback? _onWakeWordDetected;
  Timer? _listeningTimer;

  final List<String> _wakeWords = AppConstants.wakeWords;

  // Getters
  bool get isListening => _isListening;
  bool get isInitialized => _isInitialized;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final status = await Permission.microphone.request();
      if (!status.isGranted) {
        throw Exception('Microphone permission required');
      }

      _isInitialized = await _speech.initialize(
        onError: (error) => print('❌ Speech error: $error'),
        onStatus: (status) => _handleStatus(status),
      );

      if (_isInitialized) {
        print('✅ Simple wake word service initialized');
      } else {
        throw Exception('Failed to initialize speech recognition');
      }
    } catch (e) {
      print('❌ Failed to initialize: $e');
    }
  }

  void _handleStatus(String status) {
    print('📊 Wake word status: $status');
    if (status == 'done' && _isListening) {
      _restartListening();
    }
  }

  // This method is synchronous - no await needed when calling
  void startListening(VoidCallback onWakeWordDetected) {
    _onWakeWordDetected = onWakeWordDetected;
    
    if (!_isInitialized) {
      print('⚠️ Service not initialized. Call initialize() first.');
      return;
    }

    if (_isListening) return;

    _isListening = true;
    _listen();
  }

  void _listen() {
    _speech.listen(
      onResult: (result) => _processResult(result),
      listenFor: const Duration(seconds: 10),
      pauseFor: const Duration(seconds: 3),
      partialResults: true,
      listenMode: stt.ListenMode.confirmation,
    );

    _listeningTimer?.cancel();
    _listeningTimer = Timer(const Duration(seconds: 12), () {
      if (_isListening) {
        _restartListening();
      }
    });
  }

  void _processResult(stt.SpeechRecognitionResult result) {
    final recognizedText = result.recognizedWords.toLowerCase();

    for (final wakeWord in _wakeWords) {
      if (recognizedText.contains(wakeWord)) {
        print('🎤 Wake word detected: $wakeWord');
        _onWakeWordDetected?.call();
        
        // Brief pause after detection
        stopListening();
        Future.delayed(const Duration(seconds: 2), () {
          if (!_isListening && _onWakeWordDetected != null) {
            startListening(_onWakeWordDetected!);
          }
        });
        break;
      }
    }
  }

  void _restartListening() {
    stopListening();
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!_isListening && _onWakeWordDetected != null) {
        startListening(_onWakeWordDetected!);
      }
    });
  }

  void stopListening() {
    _listeningTimer?.cancel();
    _speech.stop();
    _isListening = false;
  }

  void onWakeWordDetected(VoidCallback callback) {
    _onWakeWordDetected = callback;
  }

  void dispose() {
    stopListening();
    _listeningTimer?.cancel();
    _speech.stop();
    _isInitialized = false;
    print('🧹 Simple wake word service disposed');
  }
}