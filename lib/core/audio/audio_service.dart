import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'package:speech_to_text/speech_to_text.dart';

class AudioService {
  AudioService._();

  static final AudioPlayer _sfxPlayer = AudioPlayer();
  static final AudioPlayer _ttsPlayer = AudioPlayer();
  static final FlutterTts _tts = FlutterTts();
  static final SpeechToText _stt = SpeechToText();

  static final Map<String, Uint8List> _neuralCache = {};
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
        'natural',
        'neural',
        'online',
        'wavenet',
        'studio',
        'enhanced',
        'premium',
        'google',
        'siri',
        'aria',
        'jenny',
      ];
      const roboticMarkers = [
        'espeak',
        'compact',
        'robot',
        'synth',
        'basic',
        'david',
        'zira',
        'mark',
      ];

      for (final m in humanMarkers) {
        if (name.contains(m)) score += 25;
      }
      for (final m in roboticMarkers) {
        if (name.contains(m)) score -= 40;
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

  /// Speaks text using human-sounding Google Neural TTS MP3 bytes (cached in
  /// memory for instant replay), falling back to natural local voices offline.
  static Future<void> speak(
    String text, {
    required String langCode,
    bool slow = false,
  }) async {
    final cleaned = text.replaceAll(RegExp(r'\(.*?\)'), '').trim();
    if (cleaned.isEmpty) return;

    final bcp47 = bcp47For(langCode);
    final speedParam = slow ? '0.3' : '1';
    final cacheKey = '$bcp47|$speedParam|$cleaned';

    // 1. Primary: Human Neural Voice MP3
    if (cleaned.length <= 200) {
      try {
        await _ttsPlayer.stop();
        if (kIsWeb) {
          final rawUrl =
              'https://translate.google.com/translate_tts?ie=UTF-8&tl=$bcp47&client=tw-ob&ttsspeed=$speedParam&q=${Uri.encodeComponent(cleaned)}';
          final proxyUrl =
              'https://corsproxy.io/?${Uri.encodeComponent(rawUrl)}';
          await _ttsPlayer.play(UrlSource(proxyUrl));
          return;
        } else {
          Uint8List? bytes = _neuralCache[cacheKey];
          if (bytes == null) {
            final uri = Uri.https('translate.google.com', '/translate_tts', {
              'ie': 'UTF-8',
              'tl': bcp47,
              'client': 'tw-ob',
              'ttsspeed': speedParam,
              'q': cleaned,
            });
            final resp = await http
                .get(
                  uri,
                  headers: const {
                    'User-Agent':
                        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
                    'Referer': 'https://translate.google.com/',
                  },
                )
                .timeout(const Duration(seconds: 4));
            if (resp.statusCode == 200 && resp.bodyBytes.length > 256) {
              bytes = resp.bodyBytes;
              if (_neuralCache.length > 120) _neuralCache.clear();
              _neuralCache[cacheKey] = bytes;
            }
          }
          if (bytes != null) {
            await _ttsPlayer.play(BytesSource(bytes));
            return;
          }
        }
      } catch (_) {
        // Fall through to best local natural voice
      }
    }

    // 2. Offline Fallback: Best local Neural/Natural voice via FlutterTts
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
