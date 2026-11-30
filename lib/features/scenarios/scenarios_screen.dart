import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/audio/audio_service.dart';
import '../../core/data/courses_repository.dart';
import '../../core/models/language_course.dart';
import '../../core/state/learner_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/lumi_mascot.dart';

class ScenariosScreen extends ConsumerWidget {
  const ScenariosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final code = ref.watch(learnerStateProvider).activeLanguageCode ?? 'en';
    final course = CoursesRepository.byCode(code);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('${course.flag} Real-Life Scenarios')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.skySoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    CharacterMascot(character: AppCharacter.sora, size: 66),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CULTURAL & CONVERSATION COACH',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.sky,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Practice real-world situations and learn Polite vs. Casual etiquette — not robotic sentences.',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              for (final scenario in course.scenarios) ...[
                Card(
                  child: InkWell(
                    onTap: () {
                      AudioService.playTap();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => _ScenarioPlayerScreen(
                            course: course,
                            scenario: scenario,
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: AppColors.goldSoft,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              scenario.emoji,
                              style: const TextStyle(fontSize: 28),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  scenario.title,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${scenario.setting} · ${scenario.steps.length} turn(s)',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.play_arrow_rounded,
                            color: AppColors.primary,
                            size: 28,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ScenarioPlayerScreen extends ConsumerStatefulWidget {
  final LanguageCourse course;
  final ConversationScenario scenario;

  const _ScenarioPlayerScreen({
    required this.course,
    required this.scenario,
  });

  @override
  ConsumerState<_ScenarioPlayerScreen> createState() =>
      _ScenarioPlayerScreenState();
}

class _ScenarioPlayerScreenState extends ConsumerState<_ScenarioPlayerScreen> {
  int _stepIdx = 0;
  int? _pickedChoice;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.scenario.steps.isNotEmpty) {
        AudioService.speak(
          widget.scenario.steps.first.speakerLine,
          langCode: widget.course.code,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.scenario.steps[_stepIdx];
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('${widget.scenario.emoji} ${widget.scenario.title}')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: AppColors.primarySoft,
                              child: Icon(Icons.record_voice_over_rounded, color: AppColors.primary),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                widget.scenario.setting,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            IconButton.filledTonal(
                              onPressed: () => AudioService.speak(
                                step.speakerLine,
                                langCode: widget.course.code,
                              ),
                              icon: const Icon(Icons.volume_up_rounded),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          step.speakerLine,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          step.speakerPronunciation,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          step.speakerTranslation,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.goldSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Cultural Tip: ${step.culturalNote}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Choose the best response:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < step.choices.length; i++) ...[
                  _buildChoiceCard(step.choices[i], i),
                  const SizedBox(height: 12),
                ],
                if (_pickedChoice != null) ...[
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      if (_stepIdx + 1 < widget.scenario.steps.length) {
                        setState(() {
                          _stepIdx++;
                          _pickedChoice = null;
                        });
                        AudioService.speak(
                          widget.scenario.steps[_stepIdx].speakerLine,
                          langCode: widget.course.code,
                        );
                      } else {
                        AudioService.playFinish();
                        ref.read(learnerStateProvider.notifier).awardXp(25);
                        ref
                            .read(learnerStateProvider.notifier)
                            .recordScenarioComplete();
                        Navigator.of(context).pop();
                      }
                    },
                    child: Text(
                      _stepIdx + 1 < widget.scenario.steps.length
                          ? 'Next Turn'
                          : 'Complete Scenario (+25 XP)',
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChoiceCard(ScenarioChoice choice, int index) {
    final isPicked = _pickedChoice == index;
    Color bg = AppColors.surface;
    Color border = AppColors.border;
    if (_pickedChoice != null && isPicked) {
      bg = choice.isAppropriate ? AppColors.mintSoft : AppColors.errorSoft;
      border = choice.isAppropriate ? AppColors.mint : AppColors.error;
    }

    return InkWell(
      onTap: () {
        if (_pickedChoice != null) return;
        AudioService.speak(choice.text, langCode: widget.course.code);
        if (choice.isAppropriate) {
          AudioService.playCorrect();
        } else {
          AudioService.playWrong();
        }
        setState(() => _pickedChoice = index);
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    choice.register,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.volume_up_rounded, size: 20),
                  onPressed: () =>
                      AudioService.speak(choice.text, langCode: widget.course.code),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              choice.text,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Text(
              choice.pronunciation,
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 4),
            Text(choice.translation, style: const TextStyle(fontSize: 13)),
            if (isPicked) ...[
              const Divider(height: 20),
              Text(
                choice.coachFeedback,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: choice.isAppropriate ? AppColors.mintDark : AppColors.error,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
