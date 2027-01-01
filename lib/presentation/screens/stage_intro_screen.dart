import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/game_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/localization/locale_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../game/quiz_controller.dart';
import 'quiz_screen.dart';

class StageIntroScreen extends StatelessWidget {
  const StageIntroScreen({super.key, this.stageNumber});
  final int? stageNumber;


  @override
  Widget build(BuildContext context) {
    final QuizController quizController = context.watch<QuizController>();
    final l10n = context.l10n;
    final bool isArabic = context.watch<LocaleController>().isArabic;
    final int stage = stageNumber ?? quizController.currentStageNumber;
    final String categoryName = isArabic ? 'الثقافة الإسلامية العامة' : 'General Islamic Knowledge';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.stageLabel(stage)),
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
                          GameConstants.passThresholdForStage(stage),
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
                  await quizController.startStage(stageNumber: stage);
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
