import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lingu_ai/core/data/courses_repository.dart';
import 'package:lingu_ai/core/state/learner_state.dart';
import 'package:lingu_ai/main.dart';

void main() {
  group('Top 5 World Languages Curriculum', () {
    test('Includes English, Spanish, French, Japanese, and German', () {
      expect(
        CoursesRepository.allCourses.map((c) => c.code).toList(),
        ['en', 'es', 'fr', 'ja', 'de'],
      );
    });

    for (final course in CoursesRepository.allCourses) {
      test('${course.name} teaches Pre-A1 Kindergarten to C1-C2 mastery', () {
        expect(course.scriptItems.length, greaterThanOrEqualTo(26));
        expect(course.units.length, greaterThanOrEqualTo(5));
        expect(course.units.first.cefr, contains('Pre-A1'));
        expect(course.units.last.cefr, contains('C1'));
        expect(course.scenarios, isNotEmpty);
        for (final unit in course.units) {
          expect(unit.grammar.title.isNotEmpty, isTrue);
          expect(unit.items.length, greaterThanOrEqualTo(5));
          for (final item in unit.items) {
            expect(item.emoji.isNotEmpty, isTrue);
            expect(item.mnemonic.isNotEmpty, isTrue);
            expect(item.pronunciation.isNotEmpty, isTrue);
            expect(item.examplePronunciation.isNotEmpty, isTrue);
          }
        }
      });
    }
  });

  group('SM-2 Spaced Repetition & LearnerState', () {
    test('SM-2 clamps out-of-range ratings and enforces minimum 1 day interval', () {
      final initial = SrsCardState(nextReview: DateTime.now());
      final failed = initial.review(-5);
      expect(failed.repetitions, 0);
      expect(failed.intervalDays, 1);

      final firstPass = initial.review(99);
      expect(firstPass.repetitions, 1);
      expect(firstPass.intervalDays, 1);

      final secondPass = firstPass.review(4);
      expect(secondPass.repetitions, 2);
      expect(secondPass.intervalDays, 6);
    });

    test('LearnerStateNotifier tracks XP, streaks, weak spots, and resets', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final notifier = LearnerStateNotifier(prefs);

      await notifier.selectLanguage('ja');
      expect(notifier.state.activeLanguageCode, 'ja');

      await notifier.awardXp(50);
      expect(notifier.state.totalXp, 50);
      expect(notifier.state.streakDays, 1);

      await notifier.recordReview('ja_1', 1);
      expect(notifier.state.weakSpotIds, contains('ja_1'));

      await notifier.recordReview('ja_1', 4);
      expect(notifier.state.weakSpotIds, isNot(contains('ja_1')));

      await notifier.resetAll();
      expect(notifier.state.needsOnboarding, isTrue);
      expect(notifier.state.totalXp, 0);
    });

    test('Daily quests and achievement badges unlock properly', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final notifier = LearnerStateNotifier(prefs);

      await notifier.selectLanguage('es');
      await notifier.awardXp(50);
      await notifier.markLetterMastered('es', 'A a');
      await notifier.markLetterMastered('es', 'E e');
      await notifier.markLetterMastered('es', 'Ñ ñ');
      await notifier.completeUnit('es', 1);

      expect(notifier.state.allDailyQuestsDone, isTrue);
      expect(notifier.state.unlockedBadges, contains('first_xp'));

      await notifier.claimDailyQuestBonus();
      expect(notifier.state.dailyBonusClaimed, isTrue);
      expect(notifier.state.totalXp, 80);
    });
  });

  testWidgets('App launches into 5-language onboarding screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const LinguAiApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Welcome to LinguAI'), findsOneWidget);
    expect(find.text('English'), findsAtLeastNWidgets(1));
    expect(find.text('Spanish'), findsOneWidget);
    expect(find.text('French'), findsOneWidget);
    expect(find.text('Japanese'), findsOneWidget);
    expect(find.text('German'), findsOneWidget);
  });
}
