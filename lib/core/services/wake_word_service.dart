// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:speech_to_text/speech_recognition_result.dart' as stt;
// import 'package:speech_to_text/speech_to_text.dart' as stt;
// import 'package:permission_handler/permission_handler.dart';

// typedef WakeWordCallback = void Function(String wakeWord);
// typedef ErrorCallback = void Function(String error);

// class WakeWordService {
//   static final WakeWordService _instance = WakeWordService._internal();
//   factory WakeWordService() => _instance;
//   WakeWordService._internal();

//   final stt.SpeechToText _speech = stt.SpeechToText();
  
//   bool _isInitialized = false;
//   bool _isListening = false;
//   String? _detectedWakeWord;
  
//   WakeWordCallback? _onWakeWordDetected;
//   ErrorCallback? _onError;

//   Timer? _listeningTimer;
//   static const int _listeningDuration = 5;

//   // Getters
//   bool get isListening => _isListening;
//   bool get isInitialized => _isInitialized;
//   String? get detectedWakeWord => _detectedWakeWord;

//   final List<String> _wakeWords = [
//     'hey assistant',
//     'okay assistant',
//     'hello assistant',
//   ];

//   Future<void> initialize() async {
//     if (_isInitialized) return;

//     try {
//       final status = await Permission.microphone.request();
//       if (!status.isGranted) {
//         throw Exception('Microphone permission required');
//       }

//       _isInitialized = await _speech.initialize(
//         onError: (error) => _handleError(error.errorMsg),
//         onStatus: (status) => _handleStatus(status),
//       );

//       if (_isInitialized) {
//         print('✅ Wake word service initialized');
//       }
//     } catch (e) {
//       print('❌ Failed to initialize: $e');
//       _handleError(e.toString());
//     }
//   }

//   void _handleStatus(String status) {
//     print('Speech status: $status');
//     if (status == 'done' && _isListening) {
//       Future.delayed(const Duration(milliseconds: 500), () {
//         if (_isListening) {
//           _startListeningInternal();
//         }
//       });
//     }
//   }

//   void _handleError(String error) {
//     print('❌ Wake word error: $error');
//     _onError?.call(error);
//   }

//   Future<void> startListening() async {
//     if (!_isInitialized) {
//       await initialize();
//     }

//     if (_isListening) return;

//     _isListening = true;
//     _startListeningInternal();
//   }

//   void _startListeningInternal() {
//     _speech.listen(
//       onResult: (result) => _processResult(result),
//       listenFor: const Duration(seconds: _listeningDuration),
//       pauseFor: const Duration(seconds: 2),
//       partialResults: true,
//       listenMode: stt.ListenMode.confirmation,
//     );

//     _listeningTimer?.cancel();
//     _listeningTimer = Timer(const Duration(seconds: _listeningDuration + 1), () {
//       if (_isListening) {
//         _restartListening();
//       }
//     });
//   }

//   void _processResult(stt.SpeechRecognitionResult result) {
//     final recognizedText = result.recognizedWords.toLowerCase();

//     for (final wakeWord in _wakeWords) {
//       if (recognizedText.contains(wakeWord)) {
//         _detectedWakeWord = wakeWord;
//         _onWakeWordDetected?.call(wakeWord);
        
//         stopListening();
//         Future.delayed(const Duration(seconds: 2), () {
//           if (!_isListening) {
//             startListening();
//           }
//         });
//         break;
//       }
//     }
//   }

//   void _restartListening() {
//     stopListening();
//     Future.delayed(const Duration(milliseconds: 100), () {
//       if (!_isListening) {
//         startListening();
//       }
//     });
//   }

//   Future<void> stopListening() async {
//     _listeningTimer?.cancel();
//     await _speech.stop();
//     _isListening = false;
//   }

//   void onWakeWordDetected(WakeWordCallback callback) {
//     _onWakeWordDetected = callback;
//   }

//   void onError(ErrorCallback callback) {
//     _onError = callback;
//   }

//   Future<void> dispose() async {
//     await stopListening();
//     _listeningTimer?.cancel();
//     _isInitialized = false;
//   }
// }