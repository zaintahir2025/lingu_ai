import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/audio/audio_service.dart';
import '../../core/models/language_course.dart';
import '../../core/state/learner_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/pronunciation_check_button.dart';

class ScriptLabScreen extends ConsumerStatefulWidget {
  final LanguageCourse course;

  const ScriptLabScreen({super.key, required this.course});

  @override
  ConsumerState<ScriptLabScreen> createState() => _ScriptLabScreenState();
}

class _ScriptLabScreenState extends ConsumerState<ScriptLabScreen> {
  String _selectedCategory = 'All';
  int _selectedIndex = 0;
  bool _quizMode = false;

  final _random = Random();
  List<ScriptItem> _questions = [];
  List<List<ScriptItem>> _options = [];
  int _qIndex = 0;
  int _score = 0;
  int? _pickedOption;
  bool _finished = false;

  void _speakItem(ScriptItem item) {
    final text = item.symbol.split(' ').first;
    AudioService.speak(text, langCode: widget.course.code);
  }

  void _startQuiz() {
    final pool = List<ScriptItem>.from(widget.course.scriptItems)..shuffle(_random);
    final qs = pool.take(min(8, pool.length)).toList();
    final opts = <List<ScriptItem>>[];
    for (final q in qs) {
      final distractors = widget.course.scriptItems
          .where((e) => e.symbol != q.symbol)
          .toList()
        ..shuffle(_random);
      opts.add([q, ...distractors.take(3)]..shuffle(_random));
    }
    setState(() {
      _quizMode = true;
      _questions = qs;
      _options = opts;
      _qIndex = 0;
      _score = 0;
      _pickedOption = null;
      _finished = false;
    });
    if (qs.isNotEmpty) _speakItem(qs.first);
  }

  void _answerQuiz(int idx) {
    if (_pickedOption != null) return;
    final current = _questions[_qIndex];
    final chosen = _options[_qIndex][idx];
    final correct = chosen.symbol == current.symbol;

    if (correct) {
      _score++;
      AudioService.playCorrect();
      ref
          .read(learnerStateProvider.notifier)
          .markLetterMastered(widget.course.code, current.symbol);
    } else {
      AudioService.playWrong();
    }

    setState(() => _pickedOption = idx);

    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      if (_qIndex + 1 >= _questions.length) {
        AudioService.playFinish();
        final xp = (_score * 5).clamp(10, 40).toInt();
        ref.read(learnerStateProvider.notifier).awardXp(xp);
        setState(() => _finished = true);
      } else {
        setState(() {
          _qIndex++;
          _pickedOption = null;
        });
        _speakItem(_questions[_qIndex]);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final mastered = ref.watch(learnerStateProvider).lettersFor(widget.course.code);
    final categories = <String>[
      'All',
      ...{for (final s in widget.course.scriptItems) s.category},
    ];
    final filtered = _selectedCategory == 'All'
        ? widget.course.scriptItems
        : widget.course.scriptItems
            .where((s) => s.category == _selectedCategory)
            .toList();
    final safeIdx = _selectedIndex.clamp(0, max(0, filtered.length - 1)).toInt();
    final active = filtered.isNotEmpty ? filtered[safeIdx] : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('${widget.course.flag} ${widget.course.name} Script Lab'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: () {
                if (_quizMode) {
                  setState(() => _quizMode = false);
                } else {
                  _startQuiz();
                }
              },
              icon: Icon(_quizMode ? Icons.grid_view_rounded : Icons.quiz_rounded),
              label: Text(_quizMode ? 'Explore' : 'Sound Quiz'),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: _quizMode
              ? _buildQuiz()
              : _buildExplore(categories, filtered, safeIdx, active, mastered),
        ),
      ),
    );
  }

  Widget _buildExplore(
    List<String> categories,
    List<ScriptItem> filtered,
    int safeIdx,
    ScriptItem? active,
    Set<String> mastered,
  ) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, Color(0xFF7C3AED)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.course.scriptTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.course.scriptSubtitle,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Mastered: ${mastered.length} / ${widget.course.scriptItems.length}',
                          style: const TextStyle(
                            color: AppColors.gold,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                    ),
                    onPressed: _startQuiz,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Quiz'),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (active != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.35),
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => _speakItem(active),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: 82,
                        height: 82,
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          active.symbol,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${active.name}  ·  ${active.ipa}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Listen',
                                icon: const Icon(
                                  Icons.volume_up_rounded,
                                  color: AppColors.primary,
                                ),
                                onPressed: () => _speakItem(active),
                              ),
                            ],
                          ),
                          Text(
                            active.articulationTip,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: () => AudioService.speak(
                              active.exampleWord.split(' ').first,
                              langCode: widget.course.code,
                            ),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.mintSoft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'Example: ${active.exampleWord} — ${active.exampleMeaning}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.mintDark,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          PronunciationCheckButton(
                            key: ValueKey('script_${active.symbol}'),
                            targetText: active.exampleWord.split(' ').first,
                            langCode: widget.course.code,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 46,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final cat = categories[idx];
                final selected = cat == _selectedCategory;
                return ChoiceChip(
                  label: Text(cat),
                  selected: selected,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                  onSelected: (_) {
                    AudioService.playTap();
                    setState(() {
                      _selectedCategory = cat;
                      _selectedIndex = 0;
                    });
                  },
                );
              },
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 116,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.95,
            ),
            delegate: SliverChildBuilderDelegate((context, index) {
              final item = filtered[index];
              final isSelected = index == safeIdx;
              final isMastered = mastered.contains(item.symbol);
              return InkWell(
                onTap: () {
                  AudioService.playTap();
                  setState(() => _selectedIndex = index);
                  _speakItem(item);
                  ref
                      .read(learnerStateProvider.notifier)
                      .markLetterMastered(widget.course.code, item.symbol);
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primarySoft
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : (isMastered ? AppColors.mint : AppColors.border),
                      width: isSelected ? 2.4 : 1.5,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        item.symbol,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.ipa,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }, childCount: filtered.length),
          ),
        ),
      ],
    );
  }

  Widget _buildQuiz() {
    if (_finished) {
      final xp = (_score * 5).clamp(10, 40).toInt();
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border, width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.emoji_events_rounded, size: 72, color: AppColors.gold),
                const SizedBox(height: 16),
                const Text(
                  'Script Drill Complete!',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  'Score: $_score / ${_questions.length}  ·  +$xp XP',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.mintDark,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OutlinedButton(
                      onPressed: () => setState(() => _quizMode = false),
                      child: const Text('Back to Letters'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _startQuiz,
                      child: const Text('Play Again'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    final current = _questions[_qIndex];
    final opts = _options[_qIndex];

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(
            value: (_qIndex + 1) / _questions.length,
            minHeight: 10,
            borderRadius: BorderRadius.circular(8),
            backgroundColor: AppColors.border,
            color: AppColors.primary,
          ),
          const SizedBox(height: 24),
          const Text(
            'Match this symbol to its sound:',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 20),
          Center(
            child: InkWell(
              onTap: () => _speakItem(current),
              borderRadius: BorderRadius.circular(24),
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.primary, width: 3),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      current.symbol,
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Icon(Icons.volume_up_rounded, color: AppColors.sky),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 2.1,
              ),
              itemCount: opts.length,
              itemBuilder: (context, idx) {
                final opt = opts[idx];
                final isPicked = _pickedOption == idx;
                final isCorrect = opt.symbol == current.symbol;
                Color bg = AppColors.surface;
                Color border = AppColors.border;
                if (_pickedOption != null) {
                  if (isCorrect) {
                    bg = AppColors.mintSoft;
                    border = AppColors.mint;
                  } else if (isPicked) {
                    bg = AppColors.errorSoft;
                    border = AppColors.error;
                  }
                }
                return InkWell(
                  onTap: () => _answerQuiz(idx),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: border, width: 2),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          opt.ipa,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          opt.name,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
