import 'package:flutter_tts/flutter_tts.dart';

class AudioTourService {
  final FlutterTts _tts = FlutterTts();
  bool isSpeaking = false;

  Future<void> init() async {
    await _tts.setLanguage('en-IN');
    await _tts.setSpeechRate(0.48);
    await _tts.setPitch(1.0);
  }

  Future<void> speak(String text) async {
    isSpeaking = true;
    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> stop() async {
    isSpeaking = false;
    await _tts.stop();
  }
}
