import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/game_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/localization/locale_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../game/quiz_controller.dart';
import '../../data/services/audio_service.dart';
import '../widgets/progress_bar.dart';
import 'settings_screen.dart';
import 'stage_intro_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AudioService>().playWelcome();
    });
  }

  @override
  Widget build(BuildContext context) {
    final LocaleController localeController = context.watch<LocaleController>();
    final QuizController quizController = context.watch<QuizController>();
    final l10n = context.l10n;
    final progress = quizController.progress;

    final double completionRatio =
        progress.currentStage / GameConstants.totalStages;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appName),
        actions: [
          TextButton.icon(
            onPressed: () => localeController.toggleLocale(),
            icon: const Icon(Icons.language, color: AppColors.gold),
            label: Text(
              localeController.isArabic ? l10n.english : l10n.arabic,
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
              );
            },
            icon: const Icon(Icons.settings),
            tooltip: l10n.settings,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Center(
                child: Container(
                  width: 112,
                  height: 112,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.gold, width: 2.5),
                  ),
                  child: Image.asset(
                    AppConstants.logoAssetPath,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.auto_stories,
                      size: 56,
                      color: AppColors.deepGreen,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.appName,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.deepGreen,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.totalProgressLabel(
                          progress.currentStage,
                          GameConstants.totalStages,
                          progress.totalScore,
                        ),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 12),
                      StageProgressBar(value: completionRatio),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const StageIntroScreen(),
                    ),
                  );
                },
                child: Text(
                  progress.totalScore > 0 || progress.currentStage > 1
                      ? l10n.continueGame
                      : l10n.startGame,
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => launchUrl(Uri.parse('https://www.buymeacoffee.com/'), mode: LaunchMode.externalApplication),
                icon: const Icon(Icons.coffee),
                label: Text(localeController.isArabic ? 'اشتري لي قهوة' : 'Buy me a coffee'),
                style: OutlinedButton.styleFrom(foregroundColor: AppColors.deepGreen, side: const BorderSide(color: AppColors.gold), minimumSize: const Size.fromHeight(48)),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SettingsScreen(),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.deepGreen,
                  side: const BorderSide(color: AppColors.deepGreen),
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.tune),
                label: Text(l10n.settings),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
