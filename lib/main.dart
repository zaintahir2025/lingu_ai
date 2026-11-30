import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/state/learner_state.dart';
import 'core/theme/app_theme.dart';
import 'features/home/home_shell.dart';
import 'features/onboarding/language_onboarding_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const LinguAiApp(),
    ),
  );
}

class LinguAiApp extends ConsumerWidget {
  const LinguAiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final needsOnboarding =
        ref.watch(learnerStateProvider.select((s) => s.needsOnboarding));

    return MaterialApp(
      title: 'LinguAI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: needsOnboarding ? const LanguageOnboardingScreen() : const HomeShell(),
    );
  }
}
