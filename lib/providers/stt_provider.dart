import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

class STTProvider extends ChangeNotifier {
  final SpeechToText _speech = SpeechToText();
  bool _isListening = false;
  String _recognizedText = '';
  double _confidence = 0.0;
  
  bool get isListening => _isListening;
  String get recognizedText => _recognizedText;
  double get confidence => _confidence;
  
  Future<bool> initialize() async {
    var status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      return false;
    }
    
    return await _speech.initialize(
      onError: (error) {
        _isListening = false;
        notifyListeners();
      },
      onStatus: (status) {
        _isListening = status == 'listening';
        notifyListeners();
      },
    );
  }
  
  Future<void> startListening() async {
    if (!_speech.isAvailable) {
      await initialize();
    }
    
    _recognizedText = '';
    notifyListeners();
    
    await _speech.listen(
      onResult: (result) {
        _recognizedText = result.recognizedWords;
        _confidence = result.confidence;
        notifyListeners();
      },
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 5),
      partialResults: true,
    );
  }
  
  Future<void> stopListening() async {
    await _speech.stop();
    _isListening = false;
    notifyListeners();
  }
  
  void clearText() {
    _recognizedText = '';
    notifyListeners();
  }
}
