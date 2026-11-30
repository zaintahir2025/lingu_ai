import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/audio/audio_service.dart';
import '../../core/models/language_course.dart';
import '../../core/state/learner_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/lumi_mascot.dart';
import '../../core/widgets/pronunciation_check_button.dart';

enum _SessionStage { grammar, flashcards, quiz, summary }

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

  // Quiz state
  final _random = Random();
  late List<VocabItem> _quizItems;
  late List<List<VocabItem>> _quizOptions;
  int _qIndex = 0;
  int _correctCount = 0;
  int _combo = 0;
  int _maxCombo = 0;
  int? _picked;

  @override
  void initState() {
    super.initState();
    _prepareQuiz();
  }

  void _prepareQuiz() {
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
    _picked = null;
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
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: switch (_stage) {
            _SessionStage.grammar => _buildGrammarStage(),
            _SessionStage.flashcards => _buildFlashcardStage(),
            _SessionStage.quiz => _buildQuizStage(),
            _SessionStage.summary => _buildSummaryStage(),
          },
        ),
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
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const LumiMascot(pose: LumiPose.thinking, size: 64),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'WHY IT WORKS · GRAMMAR SPOTLIGHT',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                          letterSpacing: 0.6,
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
                        const Icon(Icons.lightbulb_rounded, color: AppColors.gold),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            g.englishComparison,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Examples (tap to hear):',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  for (final (pattern, note) in g.examples) ...[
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
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              AudioService.playTap();
              setState(() => _stage = _SessionStage.flashcards);
              _speak(widget.unit.items.first.word);
            },
            icon: const Icon(Icons.arrow_forward_rounded),
            label: const Text('Start Vocabulary Cards'),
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
          const SizedBox(height: 12),
          Text(
            'Card ${_cardIndex + 1} of $total',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item.word,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.pronunciation,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => _speak(item.word),
                          icon: const Icon(Icons.volume_up_rounded),
                          label: const Text('Listen'),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          onPressed: () => _speak(item.word, slow: true),
                          icon: const Icon(Icons.slow_motion_video_rounded),
                          label: const Text('Slow'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    PronunciationCheckButton(
                      key: ValueKey(item.id),
                      targetText: item.word,
                      langCode: widget.course.code,
                    ),
                    const Divider(height: 36),
                    Text(
                      item.translation,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.mintSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        item.literalNote,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.mintDark,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    InkWell(
                      onTap: () => _speak(item.exampleSentence),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              item.exampleSentence,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.exampleTranslation,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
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
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              AudioService.playTap();
              if (_cardIndex + 1 < total) {
                setState(() => _cardIndex++);
                _speak(widget.unit.items[_cardIndex].word);
              } else {
                setState(() => _stage = _SessionStage.quiz);
                _speak(_quizItems.first.word);
              }
            },
            child: Text(
              _cardIndex + 1 < total ? 'Next Card' : 'Start Practice Quiz',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizStage() {
    final current = _quizItems[_qIndex];
    final options = _quizOptions[_qIndex];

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
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.coralSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '🔥 ${_combo}x Combo!',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.coral,
                    ),
                  ),
                )
              else
                const Text(
                  'No hearts lost — mistakes go to your Weak Spot Coach!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    current.word,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    current.pronunciation,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 10),
                  IconButton.filledTonal(
                    onPressed: () => _speak(current.word),
                    icon: const Icon(Icons.volume_up_rounded),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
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
                      opt.translation,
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
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: options[_picked!].id == current.id
                    ? AppColors.mintSoft
                    : AppColors.coralSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                options[_picked!].id == current.id
                    ? 'Great! ${current.literalNote}'
                    : 'Answer: "${current.translation}" · ${current.literalNote} (Added to Weak Spot Coach)',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                if (_qIndex + 1 < _quizItems.length) {
                  setState(() {
                    _qIndex++;
                    _picked = null;
                  });
                  _speak(_quizItems[_qIndex].word);
                } else {
                  AudioService.playFinish();
                  final xp = (_correctCount * 10 + 15 + _maxCombo * 2)
                      .clamp(20, 95)
                      .toInt();
                  final notifier = ref.read(learnerStateProvider.notifier);
                  notifier.awardXp(xp);
                  notifier.completeUnit(widget.course.code, widget.unit.index);
                  setState(() => _stage = _SessionStage.summary);
                }
              },
              child: Text(
                _qIndex + 1 < _quizItems.length ? 'Continue' : 'Finish Unit',
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryStage() {
    final xp = (_correctCount * 10 + 15 + _maxCombo * 2).clamp(20, 95).toInt();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const LumiMascot(pose: LumiPose.happy, size: 100),
                const SizedBox(height: 16),
                Text(
                  'Unit ${widget.unit.index} Complete!',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Accuracy: $_correctCount / ${_quizItems.length}  ·  Best Combo: ${_maxCombo}x  ·  +$xp XP',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.mintDark,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Back to Learning Path'),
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
