import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../audio/audio_service.dart';

class SrsCardState {
  final int repetitions;
  final int intervalDays;
  final double easinessFactor;
  final DateTime nextReview;

  const SrsCardState({
    this.repetitions = 0,
    this.intervalDays = 1,
    this.easinessFactor = 2.5,
    required this.nextReview,
  });

  bool get isDue => !nextReview.isAfter(DateTime.now());

  Map<String, dynamic> toJson() => {
    'repetitions': repetitions,
    'intervalDays': intervalDays,
    'easinessFactor': easinessFactor,
    'nextReview': nextReview.toIso8601String(),
  };

  factory SrsCardState.fromJson(Map<String, dynamic> json) => SrsCardState(
    repetitions: (json['repetitions'] as num?)?.toInt() ?? 0,
    intervalDays: (json['intervalDays'] as num?)?.toInt() ?? 1,
    easinessFactor: (json['easinessFactor'] as num?)?.toDouble() ?? 2.5,
    nextReview:
        DateTime.tryParse(json['nextReview']?.toString() ?? '') ??
        DateTime.now(),
  );

  /// Clean SM-2 algorithm with clamped quality [0..5] and >= 1 day interval.
  SrsCardState review(int quality) {
    final q = quality.clamp(0, 5);
    var reps = repetitions;
    var interval = intervalDays;
    var ef = easinessFactor;

    if (q < 3) {
      reps = 0;
      interval = 1;
    } else {
      if (reps == 0) {
        interval = 1;
      } else if (reps == 1) {
        interval = 6;
      } else {
        interval = (interval * ef).round().clamp(1, 3650);
      }
      reps += 1;
    }

    ef = (ef + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02))).clamp(1.3, 3.0);
    return SrsCardState(
      repetitions: reps,
      intervalDays: interval < 1 ? 1 : interval,
      easinessFactor: ef,
      nextReview: DateTime.now().add(Duration(days: interval < 1 ? 1 : interval)),
    );
  }
}

class LearnerState {
  final String? activeLanguageCode;
  final int totalXp;
  final int dailyXp;
  final int dailyGoal;
  final int streakDays;
  final String? lastActiveDate;
  final bool soundEnabled;
  final double speechRate;
  final Map<String, Set<String>> masteredLetters;
  final Map<String, Set<int>> completedUnits;
  final Map<String, SrsCardState> srsCards;
  final Set<String> weakSpotIds;

  const LearnerState({
    this.activeLanguageCode,
    this.totalXp = 0,
    this.dailyXp = 0,
    this.dailyGoal = 50,
    this.streakDays = 0,
    this.lastActiveDate,
    this.soundEnabled = true,
    this.speechRate = 0.48,
    this.masteredLetters = const {},
    this.completedUnits = const {},
    this.srsCards = const {},
    this.weakSpotIds = const {},
  });

  bool get needsOnboarding => activeLanguageCode == null;
  int get level => (totalXp ~/ 100) + 1;
  int get xpInCurrentLevel => totalXp % 100;

  Set<String> lettersFor(String code) => masteredLetters[code] ?? const {};
  Set<int> unitsFor(String code) => completedUnits[code] ?? const {};

  LearnerState copyWith({
    String? activeLanguageCode,
    bool clearLanguage = false,
    int? totalXp,
    int? dailyXp,
    int? dailyGoal,
    int? streakDays,
    String? lastActiveDate,
    bool? soundEnabled,
    double? speechRate,
    Map<String, Set<String>>? masteredLetters,
    Map<String, Set<int>>? completedUnits,
    Map<String, SrsCardState>? srsCards,
    Set<String>? weakSpotIds,
  }) {
    return LearnerState(
      activeLanguageCode:
          clearLanguage ? null : (activeLanguageCode ?? this.activeLanguageCode),
      totalXp: totalXp ?? this.totalXp,
      dailyXp: dailyXp ?? this.dailyXp,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      streakDays: streakDays ?? this.streakDays,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      speechRate: speechRate ?? this.speechRate,
      masteredLetters: masteredLetters ?? this.masteredLetters,
      completedUnits: completedUnits ?? this.completedUnits,
      srsCards: srsCards ?? this.srsCards,
      weakSpotIds: weakSpotIds ?? this.weakSpotIds,
    );
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden at startup.');
});

final learnerStateProvider =
    StateNotifierProvider<LearnerStateNotifier, LearnerState>((ref) {
  return LearnerStateNotifier(ref.watch(sharedPreferencesProvider));
});

class LearnerStateNotifier extends StateNotifier<LearnerState> {
  final SharedPreferences _prefs;
  static const _storageKey = 'linguai_v2_state';

  LearnerStateNotifier(this._prefs) : super(_load(_prefs)) {
    AudioService.soundEnabled = state.soundEnabled;
    AudioService.speechRate = state.speechRate;
  }

  static String _todayIso() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  static LearnerState _load(SharedPreferences prefs) {
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return const LearnerState();
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final today = _todayIso();
      final lastDate = map['lastActiveDate'] as String?;
      final sameDay = lastDate == today;

      final lettersRaw = map['masteredLetters'] as Map<String, dynamic>? ?? {};
      final letters = lettersRaw.map(
        (k, v) => MapEntry(k, Set<String>.from(v as List)),
      );

      final unitsRaw = map['completedUnits'] as Map<String, dynamic>? ?? {};
      final units = unitsRaw.map(
        (k, v) => MapEntry(k, Set<int>.from((v as List).map((e) => (e as num).toInt()))),
      );

      final srsRaw = map['srsCards'] as Map<String, dynamic>? ?? {};
      final srs = srsRaw.map(
        (k, v) => MapEntry(k, SrsCardState.fromJson(Map<String, dynamic>.from(v as Map))),
      );

      return LearnerState(
        activeLanguageCode: map['activeLanguageCode'] as String?,
        totalXp: (map['totalXp'] as num?)?.toInt() ?? 0,
        dailyXp: sameDay ? ((map['dailyXp'] as num?)?.toInt() ?? 0) : 0,
        dailyGoal: (map['dailyGoal'] as num?)?.toInt() ?? 50,
        streakDays: (map['streakDays'] as num?)?.toInt() ?? 0,
        lastActiveDate: lastDate,
        soundEnabled: map['soundEnabled'] as bool? ?? true,
        speechRate: (map['speechRate'] as num?)?.toDouble() ?? 0.48,
        masteredLetters: letters,
        completedUnits: units,
        srsCards: srs,
        weakSpotIds: Set<String>.from(map['weakSpotIds'] as List? ?? const []),
      );
    } catch (_) {
      return const LearnerState();
    }
  }

  Future<void> _save() async {
    final payload = {
      'activeLanguageCode': state.activeLanguageCode,
      'totalXp': state.totalXp,
      'dailyXp': state.dailyXp,
      'dailyGoal': state.dailyGoal,
      'streakDays': state.streakDays,
      'lastActiveDate': state.lastActiveDate,
      'soundEnabled': state.soundEnabled,
      'speechRate': state.speechRate,
      'masteredLetters': state.masteredLetters.map((k, v) => MapEntry(k, v.toList())),
      'completedUnits': state.completedUnits.map((k, v) => MapEntry(k, v.toList())),
      'srsCards': state.srsCards.map((k, v) => MapEntry(k, v.toJson())),
      'weakSpotIds': state.weakSpotIds.toList(),
    };
    await _prefs.setString(_storageKey, jsonEncode(payload));
  }

  Future<void> selectLanguage(String code) async {
    state = state.copyWith(activeLanguageCode: code);
    await _save();
  }

  Future<void> awardXp(int amount) async {
    final today = _todayIso();
    var streak = state.streakDays;
    var daily = state.dailyXp;

    if (state.lastActiveDate != today) {
      daily = 0;
      if (state.lastActiveDate == null) {
        streak = 1;
      } else {
        final prev = DateTime.tryParse(state.lastActiveDate!);
        final now = DateTime.parse(today);
        if (prev != null && now.difference(prev).inDays == 1) {
          streak += 1;
        } else {
          streak = 1;
        }
      }
    }

    state = state.copyWith(
      totalXp: state.totalXp + amount,
      dailyXp: daily + amount,
      streakDays: streak,
      lastActiveDate: today,
    );
    await _save();
  }

  Future<void> markLetterMastered(String langCode, String symbol) async {
    final updated = Map<String, Set<String>>.from(state.masteredLetters);
    updated[langCode] = {...(updated[langCode] ?? {}), symbol};
    state = state.copyWith(masteredLetters: updated);
    await _save();
  }

  Future<void> completeUnit(String langCode, int unitIndex) async {
    final updated = Map<String, Set<int>>.from(state.completedUnits);
    updated[langCode] = {...(updated[langCode] ?? {}), unitIndex};
    state = state.copyWith(completedUnits: updated);
    await _save();
  }

  Future<void> recordReview(String itemId, int quality) async {
    final updatedSrs = Map<String, SrsCardState>.from(state.srsCards);
    final current = updatedSrs[itemId] ?? SrsCardState(nextReview: DateTime.now());
    updatedSrs[itemId] = current.review(quality);

    final updatedWeak = Set<String>.from(state.weakSpotIds);
    if (quality < 3) {
      updatedWeak.add(itemId);
    } else {
      updatedWeak.remove(itemId);
    }

    state = state.copyWith(srsCards: updatedSrs, weakSpotIds: updatedWeak);
    await _save();
  }

  Future<void> setDailyGoal(int goal) async {
    state = state.copyWith(dailyGoal: goal);
    await _save();
  }

  Future<void> setSoundEnabled(bool enabled) async {
    AudioService.soundEnabled = enabled;
    state = state.copyWith(soundEnabled: enabled);
    await _save();
  }

  Future<void> setSpeechRate(double rate) async {
    AudioService.speechRate = rate;
    state = state.copyWith(speechRate: rate);
    await _save();
  }

  Future<void> resetAll() async {
    await _prefs.remove(_storageKey);
    state = const LearnerState();
  }
}
