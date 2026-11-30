import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

class AudioService {
  AudioService._();

  static final AudioPlayer _sfxPlayer = AudioPlayer();
  static final FlutterTts _tts = FlutterTts();
  static bool _ttsReady = false;
  static bool soundEnabled = true;
  static double speechRate = 0.48;

  static String bcp47For(String langCode) => switch (langCode) {
    'en' => 'en-US',
    'es' => 'es-ES',
    'fr' => 'fr-FR',
    'ja' => 'ja-JP',
    'de' => 'de-DE',
    _ => 'en-US',
  };

  static Future<void> _ensureTts() async {
    if (_ttsReady) return;
    _ttsReady = true;
    try {
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      await _tts.setSpeechRate(speechRate);
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        await _tts.setEngine('com.google.android.tts');
      }
    } catch (_) {}
  }

  static Future<void> speak(String text, {required String langCode, bool slow = false}) async {
    final cleaned = text.replaceAll(RegExp(r'\(.*?\)'), '').trim();
    if (cleaned.isEmpty) return;

    await _ensureTts();
    try {
      await _tts.stop();
      await _tts.setLanguage(bcp47For(langCode));
      await _tts.setSpeechRate(slow ? 0.28 : speechRate);
      await _tts.speak(cleaned);
    } catch (e) {
      debugPrint('TTS fallback: $e');
    }
  }

  static Future<void> playCorrect() => _playAsset('sounds/correct.wav');
  static Future<void> playWrong() => _playAsset('sounds/incorrect.wav');
  static Future<void> playFinish() => _playAsset('sounds/finish.wav');

  static Future<void> playTap() async {
    if (!soundEnabled) return;
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {}
  }

  static Future<void> _playAsset(String assetPath) async {
    if (!soundEnabled) return;
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource(assetPath));
    } catch (_) {}
  }
}
