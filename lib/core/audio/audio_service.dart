import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

class AudioService {
  AudioService._();

  static final AudioPlayer _sfxPlayer = AudioPlayer();
  static final AudioPlayer _ttsPlayer = AudioPlayer();
  static final FlutterTts _tts = FlutterTts();
  static final SpeechToText _stt = SpeechToText();

  static bool _ttsReady = false;
  static bool _sttReady = false;
  static List<dynamic> _voices = [];
  static final Map<String, Map<String, String>> _voiceCache = {};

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

  static String sttLocaleFor(String langCode) => switch (langCode) {
    'en' => 'en_US',
    'es' => 'es_ES',
    'fr' => 'fr_FR',
    'ja' => 'ja_JP',
    'de' => 'de_DE',
    _ => 'en_US',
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
      final dynamic rawVoices = await _tts.getVoices;
      if (rawVoices is List) {
        _voices = rawVoices;
      }
    } catch (_) {}
  }

  static Future<void> _selectBestHumanVoice(String bcp47) async {
    if (_voices.isEmpty) return;
    final tag = bcp47.toLowerCase().replaceAll('_', '-');
    final cached = _voiceCache[tag];
    if (cached != null) {
      try {
        await _tts.setVoice(cached);
      } catch (_) {}
      return;
    }

    final prefix = tag.split('-').first;
    Map<String, String>? bestVoice;
    var bestScore = -1000;

    for (final v in _voices) {
      if (v is! Map) continue;
      final name = (v['name'] ?? '').toString().toLowerCase();
      final localeVal = (v['locale'] ?? v['language'] ?? '').toString();
      final locale = localeVal.toLowerCase().replaceAll('_', '-');
      if (!locale.startsWith(prefix)) continue;

      var score = locale == tag ? 100 : 45;
      const humanMarkers = [
        'neural',
        'natural',
        'wavenet',
        'studio',
        'enhanced',
        'premium',
        'online',
        'google',
        'microsoft',
        'siri',
      ];
      const roboticMarkers = ['espeak', 'compact', 'robot', 'synth', 'basic'];

      for (final m in humanMarkers) {
        if (name.contains(m)) score += 20;
      }
      for (final m in roboticMarkers) {
        if (name.contains(m)) score -= 35;
      }

      if (score > bestScore) {
        bestScore = score;
        bestVoice = {
          'name': v['name'].toString(),
          'locale': localeVal,
        };
      }
    }

    if (bestVoice != null) {
      _voiceCache[tag] = bestVoice;
      try {
        await _tts.setVoice(bestVoice);
      } catch (_) {}
    }
  }

  /// Speaks text using natural human-sounding neural audio first, with
  /// intelligent natural-voice FlutterTts fallback when offline.
  static Future<void> speak(
    String text, {
    required String langCode,
    bool slow = false,
  }) async {
    final cleaned = text.replaceAll(RegExp(r'\(.*?\)'), '').trim();
    if (cleaned.isEmpty) return;

    final bcp47 = bcp47For(langCode);

    // 1. Primary: Human Neural Voice Stream (non-robotic)
    if (!slow && cleaned.length <= 200) {
      try {
        await _ttsPlayer.stop();
        final rawUrl =
            'https://translate.google.com/translate_tts?ie=UTF-8&tl=$bcp47&client=tw-ob&q=${Uri.encodeComponent(cleaned)}';
        final url = kIsWeb
            ? 'https://corsproxy.io/?${Uri.encodeComponent(rawUrl)}'
            : rawUrl;
        await _ttsPlayer.play(UrlSource(url));
        return;
      } catch (_) {
        // Fall back to best local human voice below
      }
    }

    // 2. Fallback: Best local Neural/Natural voice via FlutterTts
    await _ensureTts();
    try {
      await _tts.stop();
      await _tts.setLanguage(bcp47);
      await _selectBestHumanVoice(bcp47);
      await _tts.setSpeechRate(slow ? 0.28 : speechRate);
      await _tts.speak(cleaned);
    } catch (e) {
      debugPrint('TTS fallback error: $e');
    }
  }

  /// Starts Speech-to-Text (STT) for pronunciation checking with audible cue.
  static Future<bool> startListening({
    required String langCode,
    required void Function(String recognized, bool isFinal) onResult,
    VoidCallback? onUnavailable,
  }) async {
    await playMicCue();
    if (!_sttReady) {
      _sttReady = await _stt.initialize(
        onError: (err) => debugPrint('STT error: $err'),
      );
    }
    if (!_sttReady) {
      onUnavailable?.call();
      return false;
    }

    await _stt.listen(
      listenOptions: SpeechListenOptions(
        listenMode: ListenMode.confirmation,
      ),
      onResult: (res) => onResult(res.recognizedWords, res.finalResult),
    );
    return true;
  }

  static Future<void> stopListening() async {
    try {
      await _stt.stop();
    } catch (_) {}
  }

  static bool matchesPronunciation(String spoken, String target) {
    String norm(String s) => s
        .toLowerCase()
        .replaceAll(RegExp(r'\(.*?\)'), '')
        .replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), '')
        .trim();

    final a = norm(spoken);
    final b = norm(target);
    if (a.isEmpty || b.isEmpty) return false;
    return a == b || a.contains(b) || b.contains(a);
  }

  static Future<void> playMicCue() => _playAsset('sounds/tap.wav');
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
