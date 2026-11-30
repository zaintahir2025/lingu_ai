import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/data/courses_repository.dart';
import '../../core/state/learner_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/lumi_mascot.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(learnerStateProvider);
    final notifier = ref.read(learnerStateProvider.notifier);
    final activeCourse = CoursesRepository.byCode(state.activeLanguageCode ?? 'en');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      const LumiMascot(pose: LumiPose.happy, size: 72),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Level ${state.level} Learner',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${state.totalXp} Total XP · ${state.streakDays}-Day Streak · Active: ${activeCourse.flag} ${activeCourse.name}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Top 5 Languages Progress',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              for (final c in CoursesRepository.allCourses) ...[
                Card(
                  child: ListTile(
                    leading: Text(c.flag, style: const TextStyle(fontSize: 28)),
                    title: Text(
                      '${c.name} (${c.nativeName})',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      'Script: ${state.lettersFor(c.code).length}/${c.scriptItems.length} · Units: ${state.unitsFor(c.code).length}/${c.units.length}',
                    ),
                    trailing: c.code == activeCourse.code
                        ? const Chip(label: Text('Active'))
                        : TextButton(
                            onPressed: () => notifier.selectLanguage(c.code),
                            child: const Text('Switch'),
                          ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 18),
              const Text(
                'Achievement Badges',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 200,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.45,
                ),
                itemCount: allAchievementBadges.length,
                itemBuilder: (context, idx) {
                  final badge = allAchievementBadges[idx];
                  final unlocked = state.unlockedBadges.contains(badge.id);
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: unlocked ? AppColors.goldSoft : AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: unlocked ? AppColors.gold : AppColors.border,
                        width: unlocked ? 2 : 1.5,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          unlocked ? badge.emoji : '🔒',
                          style: const TextStyle(fontSize: 26),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          badge.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: unlocked
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          badge.description,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 18),
              const Text(
                'Preferences',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text(
                        'Sound Effects',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: const Text('Audio feedback for answers & milestones'),
                      value: state.soundEnabled,
                      onChanged: notifier.setSoundEnabled,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text(
                        'Speech Speed',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Slider(
                        min: 0.25,
                        max: 0.85,
                        divisions: 6,
                        value: state.speechRate.clamp(0.25, 0.85),
                        label: '${state.speechRate.toStringAsFixed(2)}x',
                        onChanged: notifier.setSpeechRate,
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text(
                        'Daily XP Goal',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      trailing: SegmentedButton<int>(
                        segments: const [
                          ButtonSegment(value: 30, label: Text('30')),
                          ButtonSegment(value: 50, label: Text('50')),
                          ButtonSegment(value: 100, label: Text('100')),
                        ],
                        selected: {state.dailyGoal},
                        onSelectionChanged: (s) => notifier.setDailyGoal(s.first),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                ),
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Reset All Progress?'),
                      content: const Text(
                        'This clears your XP, streak, mastered letters, and spaced repetition data.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Reset'),
                        ),
                      ],
                    ),
                  );
                  if (ok == true) {
                    await notifier.resetAll();
                  }
                },
                icon: const Icon(Icons.restart_alt_rounded),
                label: const Text('Reset Progress'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
