import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/audio/sound_service.dart';
import '../../../../core/audio/tts_service.dart';
import '../../../../core/providers/target_language_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_constants.dart';
import '../../../progress/presentation/providers/progress_controller.dart';
import '../../data/alphabet_data.dart';

class AlphabetScreen extends ConsumerStatefulWidget {
  const AlphabetScreen({super.key});

  @override
  ConsumerState<AlphabetScreen> createState() => _AlphabetScreenState();
}

class _AlphabetScreenState extends ConsumerState<AlphabetScreen> {
  String _selectedCategory = 'All';
  int _selectedIndex = 0;
  bool _quizMode = false;

  // Quiz state
  final _random = Random();
  List<AlphabetLetter> _quizQuestions = [];
  List<List<AlphabetLetter>> _quizOptions = [];
  int _quizIndex = 0;
  int _quizScore = 0;
  int? _pickedOption;
  bool _quizFinished = false;

  void _speakLetter(AlphabetLetter letter, String langCode) {
    final speakable = letter.character.split(' ').first;
    ref.read(ttsServiceProvider).speakTarget(speakable, targetLanguage: langCode);
  }

  void _startQuiz(List<AlphabetLetter> allLetters, String langCode) {
    final pool = List<AlphabetLetter>.from(allLetters)..shuffle(_random);
    final questions = pool.take(min(8, pool.length)).toList();
    final options = <List<AlphabetLetter>>[];

    for (final q in questions) {
      final distractors = allLetters
          .where((l) => l.character != q.character)
          .toList()
        ..shuffle(_random);
      final opts = [q, ...distractors.take(3)]..shuffle(_random);
      options.add(opts);
    }

    setState(() {
      _quizMode = true;
      _quizQuestions = questions;
      _quizOptions = options;
      _quizIndex = 0;
      _quizScore = 0;
      _pickedOption = null;
      _quizFinished = false;
    });

    if (questions.isNotEmpty) {
      _speakLetter(questions.first, langCode);
    }
  }

  void _answerQuiz(int optionIndex, String langCode) {
    if (_pickedOption != null) return;
    final current = _quizQuestions[_quizIndex];
    final picked = _quizOptions[_quizIndex][optionIndex];
    final isCorrect = picked.character == current.character;

    if (isCorrect) {
      _quizScore++;
      SoundService.playCorrect();
    } else {
      SoundService.playWrong();
    }

    setState(() {
      _pickedOption = optionIndex;
    });

    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      if (_quizIndex + 1 >= _quizQuestions.length) {
        SoundService.playFinish();
        final xp = (_quizScore * 5).clamp(10, 40).toInt();
        ref.read(progressControllerProvider.notifier).addXp(xp);
        setState(() {
          _quizFinished = true;
        });
      } else {
        setState(() {
          _quizIndex++;
          _pickedOption = null;
        });
        _speakLetter(_quizQuestions[_quizIndex], langCode);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final langCode = ref.watch(targetLanguageProvider);
    final script = AlphabetData.forLanguage(langCode);
    final langName = TargetLanguages.getName(langCode);

    final categories = <String>[
      'All',
      ...{for (final l in script.letters) l.category},
    ];
    final filtered = _selectedCategory == 'All'
        ? script.letters
        : script.letters.where((l) => l.category == _selectedCategory).toList();
    final safeIndex = _selectedIndex
        .clamp(0, max(0, filtered.length - 1))
        .toInt();
    final activeLetter = filtered.isNotEmpty ? filtered[safeIndex] : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('$langName Alphabet'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: () {
                if (_quizMode) {
                  setState(() => _quizMode = false);
                } else {
                  _startQuiz(script.letters, langCode);
                }
              },
              icon: Icon(
                _quizMode ? Icons.grid_view_rounded : Icons.quiz_rounded,
                color: AppColors.primaryGreen,
              ),
              label: Text(
                _quizMode ? 'Explore' : 'Practice Quiz',
                style: const TextStyle(
                  color: AppColors.primaryGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: _quizMode
              ? _buildQuizView(langCode)
              : _buildExploreView(
                  context,
                  script,
                  categories,
                  filtered,
                  safeIndex,
                  activeLetter,
                  langCode,
                ),
        ),
      ),
    );
  }

  Widget _buildExploreView(
    BuildContext context,
    LanguageScriptInfo script,
    List<String> categories,
    List<AlphabetLetter> filtered,
    int safeIndex,
    AlphabetLetter? activeLetter,
    String langCode,
  ) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primaryGreen, AppColors.accentViolet],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryGreen.withValues(alpha: 0.25),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          script.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          script.subtitle,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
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
                      foregroundColor: AppColors.primaryGreen,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                    onPressed: () => _startQuiz(script.letters, langCode),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text(
                      'Quiz',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (activeLetter != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.primaryGreen.withValues(alpha: 0.35),
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => _speakLetter(activeLetter, langCode),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceHover,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          activeLetter.character,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryGreen,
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
                              Text(
                                '${activeLetter.name}  •  ${activeLetter.phonetic}',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                tooltip: 'Listen',
                                icon: const Icon(
                                  Icons.volume_up_rounded,
                                  color: AppColors.primaryGreen,
                                ),
                                onPressed: () =>
                                    _speakLetter(activeLetter, langCode),
                              ),
                            ],
                          ),
                          Text(
                            activeLetter.soundTip,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: () => ref
                                .read(ttsServiceProvider)
                                .speakTarget(
                                  activeLetter.exampleWord.split(' ').first,
                                  targetLanguage: langCode,
                                ),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.accentTeal.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'Example: ${activeLetter.exampleWord} — ${activeLetter.exampleMeaning}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.softSuccessText,
                                ),
                              ),
                            ),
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
            height: 48,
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
                  selectedColor: AppColors.primaryGreen,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) {
                    SoundService.playTap();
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
              maxCrossAxisExtent: 120,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.95,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final letter = filtered[index];
                final isSelected = index == safeIndex;
                return InkWell(
                  onTap: () {
                    SoundService.playTap();
                    setState(() => _selectedIndex = index);
                    _speakLetter(letter, langCode);
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryGreen.withValues(alpha: 0.12)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primaryGreen
                            : AppColors.divider,
                        width: isSelected ? 2.5 : 1.5,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          letter.character,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? AppColors.primaryGreen
                                : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          letter.phonetic,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
              childCount: filtered.length,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuizView(String langCode) {
    if (_quizFinished) {
      final xp = (_quizScore * 5).clamp(10, 40);
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.divider, width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  size: 72,
                  color: AppColors.xpGold,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Alphabet Practice Complete!',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Score: $_quizScore / ${_quizQuestions.length}  •  +$xp XP',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accentTeal,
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
                      onPressed: () => _startQuiz(
                        AlphabetData.forLanguage(langCode).letters,
                        langCode,
                      ),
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

    final current = _quizQuestions[_quizIndex];
    final options = _quizOptions[_quizIndex];

    return Padding(
      padding: const EdgeInsets.all(AppConstants.space24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(
            value: (_quizIndex + 1) / _quizQuestions.length,
            minHeight: 10,
            borderRadius: BorderRadius.circular(8),
            backgroundColor: AppColors.divider,
            color: AppColors.primaryGreen,
          ),
          const SizedBox(height: 24),
          const Text(
            'Match the character to its sound:',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: InkWell(
              onTap: () => _speakLetter(current, langCode),
              borderRadius: BorderRadius.circular(24),
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.primaryGreen, width: 3),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      current.character,
                      style: const TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Icon(
                      Icons.volume_up_rounded,
                      color: AppColors.gemBlue,
                      size: 24,
                    ),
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
              itemCount: options.length,
              itemBuilder: (context, idx) {
                final opt = options[idx];
                final isPicked = _pickedOption == idx;
                final isCorrect = opt.character == current.character;

                Color bg = AppColors.surface;
                Color border = AppColors.divider;
                if (_pickedOption != null) {
                  if (isCorrect) {
                    bg = AppColors.softSuccess;
                    border = AppColors.accentTeal;
                  } else if (isPicked) {
                    bg = AppColors.softError;
                    border = AppColors.heartRed;
                  }
                }

                return InkWell(
                  onTap: () => _answerQuiz(idx, langCode),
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
                          opt.phonetic,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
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
