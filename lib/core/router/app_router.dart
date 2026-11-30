import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/learn/presentation/screens/alphabet_screen.dart';
import '../../features/learn/presentation/screens/module_flow_screen.dart';
import '../../features/learn/presentation/screens/vocabulary_list_screen.dart';
import '../../features/onboarding/presentation/screens/experience_choice_screen.dart';
import '../../features/onboarding/presentation/screens/lang_picker_screen.dart';
import '../../features/onboarding/presentation/screens/profile_setup_screen.dart';
import '../../features/onboarding/presentation/screens/survey_screen.dart';
import '../../features/onboarding/presentation/screens/tour_screen.dart';
import '../../features/review/presentation/screens/review_session_screen.dart';
import '../../features/tutor/presentation/screens/persistent_errors_screen.dart';
import '../storage/onboarding_storage.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final onboardingStorage = ref.watch(onboardingStorageProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final hasCompletedOnboarding = onboardingStorage.hasCompletedOnboarding;
      final targetLanguage = onboardingStorage.targetLanguage;
      final loc = state.matchedLocation;

      if (targetLanguage == null) {
        if (loc != '/onboarding/lang') {
          return '/onboarding/lang';
        }
      } else if (!hasCompletedOnboarding) {
        if (loc != '/experience-choice' &&
            loc != '/survey' &&
            loc != '/onboarding/tour' &&
            loc != '/onboarding/lang') {
          return '/experience-choice';
        }
      } else {
        if (loc.startsWith('/onboarding') ||
            loc == '/profile-setup' ||
            loc == '/experience-choice' ||
            loc == '/survey') {
          return '/';
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const HomeScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      GoRoute(
        path: '/alphabet',
        name: 'alphabet',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const AlphabetScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      GoRoute(
        path: '/module/:lessonId',
        name: 'module',
        pageBuilder: (context, state) {
          final lessonId = int.parse(state.pathParameters['lessonId']!);
          return CustomTransitionPage(
            key: state.pageKey,
            child: ModuleFlowScreen(lessonId: lessonId),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
          );
        },
      ),
      GoRoute(
        path: '/review/session',
        name: 'review_session',
        pageBuilder: (context, state) {
          final levelStr = state.uri.queryParameters['level'] ?? '1';
          final level = int.tryParse(levelStr) ?? 1;
          return CustomTransitionPage(
            key: state.pageKey,
            child: ReviewSessionScreen(level: level),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
          );
        },
      ),
      GoRoute(
        path: '/onboarding/lang',
        name: 'lang_picker',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const LangPickerScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      GoRoute(
        path: '/onboarding/tour',
        name: 'tour',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const TourScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      GoRoute(
        path: '/learn/vocabulary',
        name: 'vocabulary',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const VocabularyListScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      GoRoute(
        path: '/tutor/errors',
        name: 'tutor_errors',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const PersistentErrorsScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      GoRoute(
        path: '/profile-setup',
        name: 'profile_setup',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const ProfileSetupScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      GoRoute(
        path: '/experience-choice',
        name: 'experience_choice',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const ExperienceChoiceScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      GoRoute(
        path: '/survey',
        name: 'survey',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const SurveyScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
    ],
  );
});
