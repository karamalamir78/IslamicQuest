import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/game_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../game/quiz_controller.dart';
import 'quiz_screen.dart';

class StageIntroScreen extends StatelessWidget {
  const StageIntroScreen({super.key});

  String _categoryTitle(AppLocalizations l10n, String categoryId) {
    switch (categoryId) {
      case 'quran':
        return l10n.categoryQuran;
      case 'hadith':
        return l10n.categoryHadith;
      case 'seerah':
        return l10n.categorySeerah;
      case 'companions':
        return l10n.categoryCompanions;
      case 'fiqh':
        return l10n.categoryFiqh;
      case 'aqeedah':
        return l10n.categoryAqeedah;
      case 'prophets':
        return l10n.categoryProphets;
      case 'pillars':
      default:
        return l10n.categoryPillars;
    }
  }

  @override
  Widget build(BuildContext context) {
    final QuizController quizController = context.watch<QuizController>();
    final l10n = context.l10n;
    final int stageNumber = quizController.currentStageNumber;
    final String categoryName =
        _categoryTitle(l10n, quizController.currentCategory.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.stageLabel(stageNumber)),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.gold, width: 2),
                ),
                child: Column(
                  children: [
                    Text(
                      l10n.stageLabel(stageNumber),
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: AppColors.gold,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      categoryName,
                      textAlign: TextAlign.center,
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: AppColors.deepGreen,
                                fontWeight: FontWeight.w800,
                              ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cream,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        l10n.stageRulesSummary(
                          GameConstants.questionsPerStage,
                          GameConstants.passThreshold,
                        ),
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () async {
                  await quizController.startStage(stageNumber: stageNumber);
                  if (!context.mounted) return;
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(builder: (_) => const QuizScreen()),
                  );
                },
                child: Text(l10n.beginStage),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
