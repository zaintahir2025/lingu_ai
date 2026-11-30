import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/audio/audio_service.dart';
import '../../core/data/courses_repository.dart';
import '../../core/models/language_course.dart';
import '../../core/state/learner_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/lumi_mascot.dart';

class PracticeScreen extends ConsumerWidget {
  const PracticeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(learnerStateProvider);
    final course = CoursesRepository.byCode(state.activeLanguageCode ?? 'en');
    final allItems = [for (final u in course.units) ...u.items];

    final dueItems = allItems.where((item) {
      final card = state.srsCards[item.id];
      return card == null || card.isDue;
    }).toList();

    final weakItems =
        allItems.where((item) => state.weakSpotIds.contains(item.id)).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('${course.flag} Smart Review')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border, width: 1.5),
                ),
                child: Row(
                  children: [
                    const LumiMascot(pose: LumiPose.thinking, size: 70),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'TRANSPARENT SPACED REPETITION',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${dueItems.length} cards ready to review · ${weakItems.length} weak spot(s)',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Rate how easily you recalled each word (Again / Good / Easy) to schedule the exact optimal review day.',
                            style: TextStyle(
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
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: dueItems.isEmpty
                          ? null
                          : () => _openSession(context, course, dueItems, 'Daily SM-2 Review'),
                      icon: const Icon(Icons.replay_rounded),
                      label: Text('Review Due (${dueItems.length})'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: weakItems.isEmpty
                          ? null
                          : () => _openSession(context, course, weakItems, 'Weak Spot Coach'),
                      icon: const Icon(Icons.track_changes_rounded, color: AppColors.coral),
                      label: Text('Weak Spots (${weakItems.length})'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Memory Strength Breakdown',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              for (final item in allItems) ...[
                _MemoryTile(
                  course: course,
                  item: item,
                  card: state.srsCards[item.id],
                  isWeak: state.weakSpotIds.contains(item.id),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _openSession(
    BuildContext context,
    LanguageCourse course,
    List<VocabItem> items,
    String title,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _ReviewDeckScreen(
          course: course,
          items: items,
          title: title,
        ),
      ),
    );
  }
}

class _MemoryTile extends StatelessWidget {
  final LanguageCourse course;
  final VocabItem item;
  final SrsCardState? card;
  final bool isWeak;

  const _MemoryTile({
    required this.course,
    required this.item,
    required this.card,
    required this.isWeak,
  });

  @override
  Widget build(BuildContext context) {
    final statusText = isWeak
        ? 'Needs Practice'
        : (card == null
            ? 'New'
            : 'Interval: ${card!.intervalDays}d · EF ${card!.easinessFactor.toStringAsFixed(1)}');
    final badgeColor = isWeak
        ? AppColors.coral
        : (card == null ? AppColors.textSecondary : AppColors.mintDark);

    return Card(
      child: ListTile(
        onTap: () => AudioService.speak(item.word, langCode: course.code),
        title: Text(
          item.word,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text('${item.translation} · ${item.pronunciation}'),
        trailing: Text(
          statusText,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: badgeColor,
          ),
        ),
      ),
    );
  }
}

class _ReviewDeckScreen extends ConsumerStatefulWidget {
  final LanguageCourse course;
  final List<VocabItem> items;
  final String title;

  const _ReviewDeckScreen({
    required this.course,
    required this.items,
    required this.title,
  });

  @override
  ConsumerState<_ReviewDeckScreen> createState() => _ReviewDeckScreenState();
}

class _ReviewDeckScreenState extends ConsumerState<_ReviewDeckScreen> {
  int _index = 0;
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.items[_index];
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(widget.title)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LinearProgressIndicator(
                  value: (_index + 1) / widget.items.length,
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(8),
                  backgroundColor: AppColors.border,
                  color: AppColors.primary,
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
                            style: const TextStyle(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 14),
                          IconButton.filledTonal(
                            onPressed: () => AudioService.speak(
                              item.word,
                              langCode: widget.course.code,
                            ),
                            icon: const Icon(Icons.volume_up_rounded),
                          ),
                          if (_revealed) ...[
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
                            Text(
                              item.literalNote,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.mintDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              width: double.infinity,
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
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                    ),
                                  ),
                                  if (item.examplePronunciation.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      item.examplePronunciation,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 2),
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
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (!_revealed)
                  ElevatedButton(
                    onPressed: () {
                      AudioService.speak(item.word, langCode: widget.course.code);
                      setState(() => _revealed = true);
                    },
                    child: const Text('Show Answer'),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _rate(1),
                          child: const Text('Again (1d)'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.sky),
                          onPressed: () => _rate(4),
                          child: const Text('Good'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.mint),
                          onPressed: () => _rate(5),
                          child: const Text('Easy'),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _rate(int quality) {
    final item = widget.items[_index];
    ref.read(learnerStateProvider.notifier).recordReview(item.id, quality);
    if (quality >= 3) {
      AudioService.playCorrect();
    } else {
      AudioService.playWrong();
    }

    if (_index + 1 < widget.items.length) {
      setState(() {
        _index++;
        _revealed = false;
      });
    } else {
      AudioService.playFinish();
      ref.read(learnerStateProvider.notifier).awardXp(20);
      ref.read(learnerStateProvider.notifier).recordReviewSessionComplete();
      Navigator.of(context).pop();
    }
  }
}
