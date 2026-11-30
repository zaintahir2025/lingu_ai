import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/audio/audio_service.dart';
import '../../core/data/courses_repository.dart';
import '../../core/models/language_course.dart';
import '../../core/state/learner_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/lumi_mascot.dart';
import 'lesson_session_screen.dart';
import 'script_lab_screen.dart';

class LearnScreen extends ConsumerWidget {
  const LearnScreen({super.key});

  void _showLanguageSwitcher(BuildContext context, WidgetRef ref, String activeCode) {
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
                      ? const Icon(Icons.check_circle_rounded, color: AppColors.mint)
                      : null,
                  onTap: () {
                    AudioService.playTap();
                    ref.read(learnerStateProvider.notifier).selectLanguage(c.code);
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

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: InkWell(
          onTap: () => _showLanguageSwitcher(context, ref, course.code),
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(course.flag, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 8),
                Text(course.name),
                const Icon(Icons.keyboard_arrow_down_rounded),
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
          constraints: const BoxConstraints(maxWidth: 840),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Daily Goal Hero Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, Color(0xFF7C3AED)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    const LumiMascot(pose: LumiPose.happy, size: 74),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Level ${state.level} · ${course.name} Explorer',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Daily Goal: ${state.dailyXp} / ${state.dailyGoal} XP',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: goalProgress,
                              minHeight: 9,
                              backgroundColor: Colors.white.withValues(alpha: 0.25),
                              color: AppColors.gold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Today's Quests (Appealing to all ages)
              _DailyQuestsCard(state: state, ref: ref),
              const SizedBox(height: 20),

              // Unit 0: Script & Phonetics Lab (Duolingo Gap #1)
              InkWell(
                onTap: () {
                  AudioService.playTap();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ScriptLabScreen(course: course),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(20),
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
                      SvgPicture.asset('assets/images/svgs/alphabet.svg', height: 46),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'UNIT 0 · FROM COMPLETE SCRATCH',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              course.scriptTitle,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$masteredCount / ${course.scriptItems.length} sounds mastered · IPA & articulation tips',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              const Text(
                'Structured Units (Grammar + Vocabulary)',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),

              for (final unit in course.units) ...[
                _UnitCard(
                  course: course,
                  unit: unit,
                  isCompleted: completedUnits.contains(unit.index),
                ),
                const SizedBox(height: 14),
              ],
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
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Today’s Quests',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                if (state.allDailyQuestsDone && !state.dailyBonusClaimed)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.gold,
                      foregroundColor: AppColors.textPrimary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    onPressed: () {
                      AudioService.playFinish();
                      ref
                          .read(learnerStateProvider.notifier)
                          .claimDailyQuestBonus();
                    },
                    icon: const Icon(Icons.card_giftcard_rounded, size: 18),
                    label: const Text('Claim +30 XP'),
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
        border: Border.all(color: AppColors.border),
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

class _UnitCard extends StatelessWidget {
  final LanguageCourse course;
  final LearningUnit unit;
  final bool isCompleted;

  const _UnitCard({
    required this.course,
    required this.unit,
    required this.isCompleted,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () {
          AudioService.playTap();
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => LessonSessionScreen(course: course, unit: unit),
            ),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: isCompleted ? AppColors.mintSoft : AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: isCompleted
                    ? const Icon(Icons.check_rounded, color: AppColors.mintDark, size: 28)
                    : Text(
                        '${unit.index}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.skySoft,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            unit.cefr,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.sky,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            unit.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      unit.subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Grammar: ${unit.grammar.title}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.play_circle_fill_rounded, color: AppColors.primary, size: 32),
            ],
          ),
        ),
      ),
    );
  }
}
