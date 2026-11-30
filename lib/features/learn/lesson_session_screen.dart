import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/audio/audio_service.dart';
import '../../core/models/language_course.dart';
import '../../core/state/learner_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/lumi_mascot.dart';
import '../../core/widgets/pronunciation_check_button.dart';
import '../../core/widgets/tactile_ui.dart';

enum _SessionStage {
  grammar,
  flashcards,
  matchingBoard,
  sentenceArchitect,
  quiz,
  summary,
}

class LessonSessionScreen extends ConsumerStatefulWidget {
  final LanguageCourse course;
  final LearningUnit unit;

  const LessonSessionScreen({
    super.key,
    required this.course,
    required this.unit,
  });

  @override
  ConsumerState<LessonSessionScreen> createState() =>
      _LessonSessionScreenState();
}

class _LessonSessionScreenState extends ConsumerState<LessonSessionScreen> {
  _SessionStage _stage = _SessionStage.grammar;
  int _cardIndex = 0;

  // Matching board state (4 pairs)
  late List<VocabItem> _matchLeft;
  late List<VocabItem> _matchRight;
  String? _selectedLeftId;
  final Set<String> _matchedIds = {};
  String? _wrongPairMessage;

  // Sentence Architect state (tap-to-order scrambled words)
  late List<VocabItem> _sentenceItems;
  int _sentenceIndex = 0;
  List<String> _targetTokens = [];
  List<String> _sentenceBank = [];
  List<int> _chosenTokenIndices = [];
  bool _sentenceChecked = false;
  bool _sentenceCorrect = false;

  // Quiz state (alternating Meaning Match & Listening Challenge)
  final _random = Random();
  late List<VocabItem> _quizItems;
  late List<List<VocabItem>> _quizOptions;
  int _qIndex = 0;
  int _correctCount = 0;
  int _combo = 0;
  int _maxCombo = 0;
  int? _picked;

  late final ConfettiController _confetti;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    _prepareActivities();
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _prepareActivities() {
    final pool = List<VocabItem>.from(widget.unit.items)..shuffle(_random);
    _matchLeft = pool.take(4).toList();
    _matchRight = List<VocabItem>.from(_matchLeft)..shuffle(_random);

    _quizItems = List<VocabItem>.from(widget.unit.items)..shuffle(_random);
    _quizOptions = _quizItems.map((item) {
      final others = widget.unit.items
          .where((e) => e.id != item.id)
          .toList()
        ..shuffle(_random);
      return [item, ...others.take(3)]..shuffle(_random);
    }).toList();
    _qIndex = 0;
    _correctCount = 0;
    _combo = 0;
    _maxCombo = 0;
    _picked = null;

    _sentenceItems = pool
        .where((e) => _tokenizeSentence(e.exampleSentence).length >= 2)
        .take(2)
        .toList();
    if (_sentenceItems.isNotEmpty) {
      _prepareSentenceRound(0);
    }
  }

  List<String> _tokenizeSentence(String sentence) {
    final trimmed = sentence.trim();
    if (trimmed.contains(' ')) {
      return trimmed
          .split(RegExp(r'\s+'))
          .where((t) => t.isNotEmpty)
          .toList();
    }
    final runes = trimmed.runes.toList();
    final tokens = <String>[];
    final step = runes.length > 6 ? 2 : 1;
    for (var i = 0; i < runes.length; i += step) {
      final end = (i + step).clamp(0, runes.length);
      tokens.add(String.fromCharCodes(runes.sublist(i, end)));
    }
    return tokens;
  }

  void _prepareSentenceRound(int index) {
    _sentenceIndex = index;
    _targetTokens = _tokenizeSentence(_sentenceItems[index].exampleSentence);
    _sentenceBank = List<String>.from(_targetTokens)..shuffle(_random);
    _chosenTokenIndices = [];
    _sentenceChecked = false;
    _sentenceCorrect = false;
  }

  void _speak(String text, {bool slow = false}) {
    AudioService.speak(text, langCode: widget.course.code, slow: slow);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Unit ${widget.unit.index}: ${widget.unit.title}'),
      ),
      body: Stack(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: switch (_stage) {
                _SessionStage.grammar => _buildGrammarStage(),
                _SessionStage.flashcards => _buildFlashcardStage(),
                _SessionStage.matchingBoard => _buildMatchingBoardStage(),
                _SessionStage.sentenceArchitect =>
                  _buildSentenceArchitectStage(),
                _SessionStage.quiz => _buildQuizStage(),
                _SessionStage.summary => _buildSummaryStage(),
              },
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                AppColors.primary,
                AppColors.mint,
                AppColors.gold,
                AppColors.coral,
                AppColors.sky,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrammarStage() {
    final g = widget.unit.grammar;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.mintSoft,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: AppColors.mint.withValues(alpha: 0.4),
                width: 2,
              ),
            ),
            child: Row(
              children: [
                const CharacterMascot(character: AppCharacter.kiko, size: 68),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'KIKO’S GRAMMAR SPOTLIGHT · WHY IT WORKS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.mintDark,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        g.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    g.summary,
                    style: const TextStyle(fontSize: 15, height: 1.5),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.goldSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.lightbulb_rounded,
                          color: AppColors.gold,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            g.englishComparison,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Examples (tap to hear human pronunciation):',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  for (final (pattern, note) in g.examples)
                    InkWell(
                      onTap: () => _speak(pattern),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.volume_up_rounded,
                              size: 20,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    pattern,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    note,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          TactileButton(
            label: 'Learn Vocabulary Cards',
            icon: Icons.arrow_forward_rounded,
            onPressed: () {
              setState(() => _stage = _SessionStage.flashcards);
              _speak(widget.unit.items.first.word);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFlashcardStage() {
    final item = widget.unit.items[_cardIndex];
    final total = widget.unit.items.length;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(
            value: (_cardIndex + 1) / total,
            minHeight: 10,
            borderRadius: BorderRadius.circular(8),
            backgroundColor: AppColors.border,
            color: AppColors.primary,
          ),
          const SizedBox(height: 10),
          Text(
            'Teach Step · Card ${_cardIndex + 1} of $total',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: SingleChildScrollView(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Text(
                          item.emoji,
                          style: const TextStyle(fontSize: 40),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        item.word,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Romanized / Sound: ${item.pronunciation}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TactileButton(
                            label: 'Listen',
                            icon: Icons.volume_up_rounded,
                            onPressed: () => _speak(item.word),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton.icon(
                            onPressed: () => _speak(item.word, slow: true),
                            icon: const Icon(Icons.slow_motion_video_rounded),
                            label: const Text('Slow'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      PronunciationCheckButton(
                        key: ValueKey(item.id),
                        targetText: item.word,
                        langCode: widget.course.code,
                      ),
                      const Divider(height: 28),
                      // Detailed translation breakdown
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'MEANING',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.translation,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.mintSoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'WHY & HOW TO USE IT',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: AppColors.mintDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.literalNote,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (item.mnemonic.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.goldSoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.lightbulb_outline_rounded,
                                    size: 14,
                                    color: Color(0xFFB45309),
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'MEMORY HOOK',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFFB45309),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.mnemonic,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      InkWell(
                        onTap: () => _speak(item.exampleSentence),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.volume_up_rounded,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.exampleSentence,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14,
                                      ),
                                    ),
                                    if (item.examplePronunciation.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        item.examplePronunciation,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 2),
                                    Text(
                                      item.exampleTranslation,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TactileButton(
            label: _cardIndex + 1 < total
                ? 'Next Card'
                : 'Start Matching Challenge',
            icon: Icons.arrow_forward_rounded,
            onPressed: () {
              if (_cardIndex + 1 < total) {
                setState(() => _cardIndex++);
                _speak(widget.unit.items[_cardIndex].word);
              } else {
                setState(() => _stage = _SessionStage.matchingBoard);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMatchingBoardStage() {
    final allMatched = _matchedIds.length == _matchLeft.length;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              CharacterMascot(character: AppCharacter.sora, size: 52),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WARM-UP GAME · MATCH THE PAIRS',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.sky,
                      ),
                    ),
                    Text(
                      'Tap a word on the left, then its meaning on the right.',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_wrongPairMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                _wrongPairMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.coral,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: ListView.separated(
                    itemCount: _matchLeft.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, idx) {
                      final item = _matchLeft[idx];
                      final done = _matchedIds.contains(item.id);
                      final selected = _selectedLeftId == item.id;
                      return InkWell(
                        onTap: done
                            ? null
                            : () {
                                _speak(item.word);
                                setState(() {
                                  _selectedLeftId = item.id;
                                  _wrongPairMessage = null;
                                });
                              },
                        borderRadius: BorderRadius.circular(16),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: done
                                ? AppColors.mintSoft
                                : (selected
                                    ? AppColors.primarySoft
                                    : AppColors.surface),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: done
                                  ? AppColors.mint
                                  : (selected
                                      ? AppColors.primary
                                      : AppColors.border),
                              width: 2,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                item.word,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: done
                                      ? AppColors.mintDark
                                      : AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.pronunciation,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: done
                                      ? AppColors.mintDark
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ListView.separated(
                    itemCount: _matchRight.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, idx) {
                      final item = _matchRight[idx];
                      final done = _matchedIds.contains(item.id);
                      return InkWell(
                        onTap: done || _selectedLeftId == null
                            ? null
                            : () {
                                if (_selectedLeftId == item.id) {
                                  AudioService.playCorrect();
                                  setState(() {
                                    _matchedIds.add(item.id);
                                    _selectedLeftId = null;
                                    _wrongPairMessage = null;
                                  });
                                } else {
                                  AudioService.playWrong();
                                  setState(() {
                                    _selectedLeftId = null;
                                    _wrongPairMessage =
                                        'Not quite — try matching that pair again!';
                                  });
                                }
                              },
                        borderRadius: BorderRadius.circular(16),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: done ? AppColors.mintSoft : AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: done ? AppColors.mint : AppColors.border,
                              width: 2,
                            ),
                          ),
                          child: Text(
                            item.translation,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: done
                                  ? AppColors.mintDark
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TactileButton(
            label: allMatched
                ? (_sentenceItems.isNotEmpty
                    ? 'Continue to Sentence Architect'
                    : 'Continue to Quiz Arena')
                : 'Match all 4 pairs',
            color: AppColors.mint,
            shadowColor: AppColors.mintDark,
            onPressed: allMatched
                ? () {
                    if (_sentenceItems.isNotEmpty) {
                      setState(() => _stage = _SessionStage.sentenceArchitect);
                      _speak(_sentenceItems.first.exampleSentence);
                    } else {
                      setState(() => _stage = _SessionStage.quiz);
                      _speak(_quizItems.first.word);
                    }
                  }
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildSentenceArchitectStage() {
    final item = _sentenceItems[_sentenceIndex];
    final total = _sentenceItems.length;
    final builtTokens =
        _chosenTokenIndices.map((idx) => _sentenceBank[idx]).toList();
    final isComplete = _chosenTokenIndices.length == _targetTokens.length;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(
            value: (_sentenceIndex + 1) / total,
            minHeight: 10,
            borderRadius: BorderRadius.circular(8),
            backgroundColor: AppColors.border,
            color: AppColors.sky,
          ),
          const SizedBox(height: 10),
          Text(
            'Sentence Architect · ${_sentenceIndex + 1} of $total',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          const CharacterMascot(
                            character: AppCharacter.kiko,
                            size: 56,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'BUILD THIS SENTENCE',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.sky,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.exampleTranslation,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (item.examplePronunciation.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Romanized: ${item.examplePronunciation}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  children: [
                                    OutlinedButton.icon(
                                      onPressed: () =>
                                          _speak(item.exampleSentence),
                                      icon: const Icon(
                                        Icons.volume_up_rounded,
                                        size: 16,
                                      ),
                                      label: const Text('Listen'),
                                    ),
                                    OutlinedButton.icon(
                                      onPressed: () => _speak(
                                        item.exampleSentence,
                                        slow: true,
                                      ),
                                      icon: const Icon(
                                        Icons.slow_motion_video_rounded,
                                        size: 16,
                                      ),
                                      label: const Text('Slow'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    constraints: const BoxConstraints(minHeight: 84),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: _sentenceChecked
                            ? (_sentenceCorrect
                                ? AppColors.mint
                                : AppColors.coral)
                            : AppColors.border,
                        width: 2,
                      ),
                    ),
                    child: builtTokens.isEmpty
                        ? const Center(
                            child: Text(
                              'Tap the word blocks below in order',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          )
                        : Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: List.generate(
                              _chosenTokenIndices.length,
                              (pos) {
                                final tokenIdx = _chosenTokenIndices[pos];
                                return ActionChip(
                                  label: Text(
                                    _sentenceBank[tokenIdx],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                    ),
                                  ),
                                  backgroundColor: AppColors.primarySoft,
                                  side: const BorderSide(
                                    color: AppColors.primary,
                                  ),
                                  onPressed: _sentenceChecked
                                      ? null
                                      : () {
                                          AudioService.playTap();
                                          setState(
                                            () => _chosenTokenIndices
                                                .removeAt(pos),
                                          );
                                        },
                                );
                              },
                            ),
                          ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: List.generate(_sentenceBank.length, (idx) {
                      final used = _chosenTokenIndices.contains(idx);
                      return ActionChip(
                        label: Text(
                          _sentenceBank[idx],
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: used
                                ? Colors.transparent
                                : AppColors.textPrimary,
                          ),
                        ),
                        backgroundColor:
                            used ? AppColors.border : AppColors.surface,
                        side: BorderSide(
                          color: used ? AppColors.border : AppColors.sky,
                        ),
                        onPressed: used || _sentenceChecked
                            ? null
                            : () {
                                AudioService.playTap();
                                setState(() => _chosenTokenIndices.add(idx));
                              },
                      );
                    }),
                  ),
                  if (_sentenceChecked) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _sentenceCorrect
                            ? AppColors.mintSoft
                            : AppColors.coralSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        _sentenceCorrect
                            ? 'Spot on! "${item.exampleSentence}"${item.examplePronunciation.isNotEmpty ? ' (${item.examplePronunciation})' : ''}'
                            : 'Expected: "${item.exampleSentence}"${item.examplePronunciation.isNotEmpty ? ' (${item.examplePronunciation})' : ''}',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: _sentenceCorrect
                              ? AppColors.mintDark
                              : AppColors.coral,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          TactileButton(
            label: !_sentenceChecked
                ? 'Check Sentence'
                : (_sentenceIndex + 1 < total
                    ? 'Next Sentence'
                    : 'Enter Quiz Arena'),
            color: _sentenceChecked
                ? (_sentenceCorrect ? AppColors.mint : AppColors.coral)
                : AppColors.sky,
            shadowColor: _sentenceChecked
                ? (_sentenceCorrect ? AppColors.mintDark : AppColors.error)
                : AppColors.primaryDark,
            onPressed: !_sentenceChecked
                ? (isComplete
                    ? () {
                        final sep =
                            item.exampleSentence.contains(' ') ? ' ' : '';
                        final answer = builtTokens.join(sep);
                        final target = _targetTokens.join(sep);
                        final ok = answer == target;
                        if (ok) {
                          AudioService.playCorrect();
                          _speak(item.exampleSentence);
                        } else {
                          AudioService.playWrong();
                        }
                        ref
                            .read(learnerStateProvider.notifier)
                            .recordReview(item.id, ok ? 4 : 1);
                        setState(() {
                          _sentenceChecked = true;
                          _sentenceCorrect = ok;
                        });
                      }
                    : null)
                : () {
                    if (_sentenceIndex + 1 < total) {
                      setState(() => _prepareSentenceRound(_sentenceIndex + 1));
                      _speak(_sentenceItems[_sentenceIndex].exampleSentence);
                    } else {
                      setState(() => _stage = _SessionStage.quiz);
                      _speak(_quizItems.first.word);
                    }
                  },
          ),
        ],
      ),
    );
  }

  Widget _buildQuizStage() {
    final current = _quizItems[_qIndex];
    final options = _quizOptions[_qIndex];
    final isListeningMode = _qIndex.isOdd;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(
            value: (_qIndex + 1) / _quizItems.length,
            minHeight: 10,
            borderRadius: BorderRadius.circular(8),
            backgroundColor: AppColors.border,
            color: AppColors.mint,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_combo >= 2)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.coralSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '🔥 ${_combo}x Combo Streak!',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.coral,
                    ),
                  ),
                )
              else
                Text(
                  isListeningMode
                      ? '🎧 Listening Challenge — Tap what you hear!'
                      : '🎯 Meaning Match — Choose the right translation!',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  if (!isListeningMode) ...[
                    Text(
                      current.word,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      current.pronunciation,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 10),
                  ] else ...[
                    const Text(
                      'Tap to listen carefully:',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TactileButton(
                        label: 'Listen',
                        icon: Icons.volume_up_rounded,
                        onPressed: () => _speak(current.word),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: () => _speak(current.word, slow: true),
                        icon: const Icon(Icons.slow_motion_video_rounded),
                        label: const Text('Slow'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: ListView.separated(
              itemCount: options.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, idx) {
                final opt = options[idx];
                final isPicked = _picked == idx;
                final isCorrect = opt.id == current.id;

                Color bg = AppColors.surface;
                Color border = AppColors.border;
                if (_picked != null) {
                  if (isCorrect) {
                    bg = AppColors.mintSoft;
                    border = AppColors.mint;
                  } else if (isPicked) {
                    bg = AppColors.errorSoft;
                    border = AppColors.error;
                  }
                }

                return InkWell(
                  onTap: () {
                    if (_picked != null) return;
                    final ok = opt.id == current.id;
                    if (ok) {
                      _correctCount++;
                      _combo++;
                      if (_combo > _maxCombo) _maxCombo = _combo;
                      AudioService.playCorrect();
                      ref
                          .read(learnerStateProvider.notifier)
                          .recordReview(current.id, 4);
                    } else {
                      _combo = 0;
                      AudioService.playWrong();
                      ref
                          .read(learnerStateProvider.notifier)
                          .recordReview(current.id, 1);
                    }
                    setState(() => _picked = idx);
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: border, width: 2),
                    ),
                    child: Text(
                      isListeningMode ? opt.word : opt.translation,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_picked != null) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: options[_picked!].id == current.id
                    ? AppColors.mintSoft
                    : AppColors.coralSoft,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  CharacterMascot(
                    character: options[_picked!].id == current.id
                        ? AppCharacter.toby
                        : AppCharacter.lumi,
                    pose: options[_picked!].id == current.id
                        ? LumiPose.happy
                        : LumiPose.thinking,
                    size: 46,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      options[_picked!].id == current.id
                          ? 'Awesome! "${current.word}" = "${current.translation}"\nNote: ${current.literalNote}'
                          : 'Correct: "${current.word}" = "${current.translation}"\nWhy: ${current.literalNote}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TactileButton(
              label: _qIndex + 1 < _quizItems.length ? 'Continue' : 'Finish Unit',
              color: AppColors.mint,
              shadowColor: AppColors.mintDark,
              onPressed: () {
                if (_qIndex + 1 < _quizItems.length) {
                  setState(() {
                    _qIndex++;
                    _picked = null;
                  });
                  _speak(_quizItems[_qIndex].word);
                } else {
                  AudioService.playFinish();
                  _confetti.play();
                  final xp = (_correctCount * 10 + 20 + _maxCombo * 2)
                      .clamp(25, 100)
                      .toInt();
                  final notifier = ref.read(learnerStateProvider.notifier);
                  notifier.awardXp(xp);
                  notifier.completeUnit(widget.course.code, widget.unit.index);
                  setState(() => _stage = _SessionStage.summary);
                }
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryStage() {
    final xp = (_correctCount * 10 + 20 + _maxCombo * 2)
        .clamp(25, 100)
        .toInt();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CharacterMascot(
                      character: AppCharacter.lumi,
                      pose: LumiPose.happy,
                      size: 86,
                    ),
                    SizedBox(width: 10),
                    CharacterMascot(character: AppCharacter.toby, size: 78),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Unit ${widget.unit.index} Mastered!',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Accuracy: $_correctCount / ${_quizItems.length}  ·  Best Combo: ${_maxCombo}x  ·  +$xp XP',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.mintDark,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: TactileButton(
                    label: 'Back to Learning Path',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
