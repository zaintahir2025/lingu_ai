import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lingu_ai/l10n/app_localizations.dart';
import '../../../../core/providers/target_language_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/shared/app_card.dart';
import '../../../user/presentation/controllers/user_controller.dart';

class LangPickerScreen extends ConsumerWidget {
  const LangPickerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userState = ref.watch(userControllerProvider);
    final loc = AppLocalizations.of(context)!;

    const topLanguages = [
      ('English', '🇬🇧', 'en', 'Global #1 • 26 Letters & Phonics'),
      ('Spanish', '🇪🇸', 'es', 'Global #2 • 27 Letters + Ñ & Sounds'),
      ('French', '🇫🇷', 'fr', 'Global #3 • 26 Letters & Accents'),
      ('Japanese', '🇯🇵', 'ja', 'Global #4 • 46 Hiragana From Scratch'),
      ('German', '🇩🇪', 'de', 'Global #5 • 26 Letters + Ä, Ö, Ü, ß'),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: AppCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    loc.whatLanguageLearn,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Top 5 most learned languages — start from complete scratch with alphabets & sounds.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 24),
                  for (final (name, flag, code, subtitle) in topLanguages) ...[
                    _buildLangOption(
                      context,
                      ref,
                      name,
                      subtitle,
                      flag,
                      code,
                      userState.isLoading,
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (userState.isLoading) ...[
                    const SizedBox(height: 12),
                    const CircularProgressIndicator(),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLangOption(
    BuildContext context,
    WidgetRef ref,
    String name,
    String subtitle,
    String flag,
    String code,
    bool isLoading,
  ) {
    return InkWell(
      onTap: isLoading
          ? null
          : () async {
              await ref
                  .read(targetLanguageProvider.notifier)
                  .switchLanguage(code);
              if (context.mounted) {
                context.go('/experience-choice');
              }
            },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.divider, width: 2),
          borderRadius: BorderRadius.circular(16),
          color: AppColors.surface,
        ),
        child: Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 32)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.primaryGreen,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
