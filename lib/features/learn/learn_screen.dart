import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/audio/audio_service.dart';
import '../../core/data/courses_repository.dart';
import '../../core/models/language_course.dart';
import '../../core/state/learner_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/lumi_mascot.dart';
import '../../core/widgets/tactile_ui.dart';
import 'lesson_session_screen.dart';
import 'script_lab_screen.dart';

class LearnScreen extends ConsumerWidget {
  const LearnScreen({super.key});

  void _showLanguageSwitcher(
    BuildContext context,
    WidgetRef ref,
    String activeCode,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Switch Language (Top 5 Global)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              for (final c in CoursesRepository.allCourses)
                ListTile(
                  leading: Text(c.flag, style: const TextStyle(fontSize: 28)),
                  title: Text(
                    '${c.name} (${c.nativeName})',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(c.globalRank),
                  trailing: c.code == activeCode
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.mint,
                        )
                      : null,
                  onTap: () {
                    AudioService.playTap();
                    ref
                        .read(learnerStateProvider.notifier)
                        .selectLanguage(c.code);
                    Navigator.pop(ctx);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(learnerStateProvider);
    final course = CoursesRepository.byCode(state.activeLanguageCode ?? 'en');
    final masteredCount = state.lettersFor(course.code).length;
    final completedUnits = state.unitsFor(course.code);
    final goalProgress = (state.dailyXp / state.dailyGoal).clamp(0.0, 1.0);

    // Find next active unit index
    int nextUnit = course.units.first.index;
    for (final u in course.units) {
      if (!completedUnits.contains(u.index)) {
        nextUnit = u.index;
        break;
      }
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: InkWell(
          onTap: () => _showLanguageSwitcher(context, ref, course.code),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border, width: 1.5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(course.flag, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 8),
                Text(
                  course.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
              ],
            ),
          ),
        ),
        actions: [
          _StatChip(
            icon: Icons.local_fire_department_rounded,
            color: AppColors.coral,
            label: '${state.streakDays}d',
          ),
          const SizedBox(width: 8),
          _StatChip(
            icon: Icons.bolt_rounded,
            color: AppColors.gold,
            label: '${state.totalXp} XP',
          ),
          const SizedBox(width: 14),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              // Hero Banner with Lumi
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, Color(0xFF7C3AED)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const CharacterMascot(
                      character: AppCharacter.lumi,
                      pose: LumiPose.happy,
                      size: 78,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'LEVEL ${state.level} · ${course.nativeName.toUpperCase()}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Daily Goal: ${state.dailyXp} / ${state.dailyGoal} XP',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: goalProgress,
                              minHeight: 10,
                              backgroundColor: Colors.white.withValues(
                                alpha: 0.25,
                              ),
                              color: AppColors.gold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Today's Quests
              _DailyQuestsCard(state: state, ref: ref),
              const SizedBox(height: 22),

              // Unit 0: Script & Phonetics Lab with Kiko
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: AppColors.mint.withValues(alpha: 0.5),
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    const CharacterMascot(
                      character: AppCharacter.kiko,
                      size: 66,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              SvgPicture.asset(
                                'assets/images/svgs/alphabet.svg',
                                height: 20,
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'UNIT 0 · ALPHABET & SOUNDS',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.mintDark,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            course.scriptTitle,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$masteredCount / ${course.scriptItems.length} mastered · Tap to hear human audio',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TactileButton(
                            label: 'Open Script Lab',
                            icon: Icons.abc_rounded,
                            color: AppColors.mint,
                            shadowColor: AppColors.mintDark,
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ScriptLabScreen(course: course),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),

              // Winding Duolingo-style Learning Path
              const Text(
                'Your Learning Path',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 14),

              for (var i = 0; i < course.units.length; i++) ...[
                _WindingPathUnitNode(
                  course: course,
                  unit: course.units[i],
                  positionIndex: i,
                  isCompleted: completedUnits.contains(course.units[i].index),
                  isCurrent: course.units[i].index == nextUnit,
                ),
                if (i + 1 < course.units.length)
                  const Center(
                    child: SizedBox(
                      height: 26,
                      child: VerticalDivider(
                        width: 4,
                        thickness: 3,
                        color: AppColors.border,
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _WindingPathUnitNode extends StatelessWidget {
  final LanguageCourse course;
  final LearningUnit unit;
  final int positionIndex;
  final bool isCompleted;
  final bool isCurrent;

  const _WindingPathUnitNode({
    required this.course,
    required this.unit,
    required this.positionIndex,
    required this.isCompleted,
    required this.isCurrent,
  });

  @override
  Widget build(BuildContext context) {
    // Winding S-curve offset
    final alignment = switch (positionIndex % 3) {
      0 => Alignment.centerLeft,
      1 => Alignment.center,
      _ => Alignment.centerRight,
    };

    final companion = switch (positionIndex % 3) {
      0 => AppCharacter.lumi,
      1 => AppCharacter.sora,
      _ => AppCharacter.toby,
    };

    final nodeColor = isCompleted
        ? AppColors.mint
        : (isCurrent ? AppColors.primary : AppColors.surface);
    final lipColor = isCompleted
        ? AppColors.mintDark
        : (isCurrent ? AppColors.primaryDark : AppColors.border);

    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isCurrent
                  ? AppColors.primary
                  : (isCompleted ? AppColors.mint : AppColors.border),
              width: isCurrent ? 2.5 : 1.6,
            ),
            boxShadow: isCurrent
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.14),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () {
                  AudioService.playTap();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          LessonSessionScreen(course: course, unit: unit),
                    ),
                  );
                },
                child: Container(
                  width: 66,
                  height: 66,
                  decoration: BoxDecoration(
                    color: nodeColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: lipColor,
                        offset: const Offset(0, 5),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: isCompleted
                      ? const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 32,
                        )
                      : Text(
                          '${unit.index}',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: isCurrent
                                ? Colors.white
                                : AppColors.primary,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? AppColors.primarySoft
                                : AppColors.skySoft,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            isCurrent
                                ? 'UP NEXT · ${unit.cefr}'
                                : 'UNIT ${unit.index} · ${unit.cefr}',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: isCurrent
                                  ? AppColors.primary
                                  : AppColors.sky,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      unit.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Grammar + ${unit.items.length} words + 3-mode Quiz',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TactileButton(
                      label: isCompleted ? 'Practice Again' : 'Start Lesson',
                      icon: Icons.play_arrow_rounded,
                      color: isCompleted ? AppColors.mint : AppColors.primary,
                      shadowColor: isCompleted
                          ? AppColors.mintDark
                          : AppColors.primaryDark,
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                LessonSessionScreen(course: course, unit: unit),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              CharacterMascot(character: companion, size: 52),
            ],
          ),
        ),
      ),
    );
  }
}

class _DailyQuestsCard extends StatelessWidget {
  final LearnerState state;
  final WidgetRef ref;

  const _DailyQuestsCard({required this.state, required this.ref});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CharacterMascot(character: AppCharacter.toby, size: 34),
                const SizedBox(width: 8),
                const Text(
                  'Today’s Quests',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                if (state.allDailyQuestsDone && !state.dailyBonusClaimed)
                  TactileButton(
                    label: 'Claim +30 XP',
                    icon: Icons.card_giftcard_rounded,
                    color: AppColors.gold,
                    shadowColor: const Color(0xFFD99B00),
                    textColor: AppColors.textPrimary,
                    onPressed: () {
                      AudioService.playFinish();
                      ref
                          .read(learnerStateProvider.notifier)
                          .claimDailyQuestBonus();
                    },
                  )
                else if (state.dailyBonusClaimed)
                  const Chip(
                    label: Text(
                      'Bonus Claimed ✓',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: AppColors.mintDark,
                      ),
                    ),
                    backgroundColor: AppColors.mintSoft,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            _QuestRow(
              label: 'Earn ${state.dailyGoal} XP',
              current: state.dailyXp,
              target: state.dailyGoal,
              color: AppColors.gold,
            ),
            const SizedBox(height: 8),
            _QuestRow(
              label: 'Practice 3 Script Sounds',
              current: state.dailyScriptDrills,
              target: 3,
              color: AppColors.primary,
            ),
            const SizedBox(height: 8),
            _QuestRow(
              label: 'Finish 1 Unit, Scenario or Review',
              current: state.dailyLessonsDone,
              target: 1,
              color: AppColors.mint,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuestRow extends StatelessWidget {
  final String label;
  final int current;
  final int target;
  final Color color;

  const _QuestRow({
    required this.label,
    required this.current,
    required this.target,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (current / target).clamp(0.0, 1.0);
    final done = current >= target;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: done ? AppColors.mintDark : AppColors.textPrimary,
                ),
              ),
            ),
            Text(
              '${current.clamp(0, target)}/$target',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            backgroundColor: AppColors.border,
            color: done ? AppColors.mint : color,
          ),
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;

  const _StatChip({
    required this.icon,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
