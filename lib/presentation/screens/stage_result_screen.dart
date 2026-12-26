import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/game_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/localization/locale_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/time_formatter.dart';
import '../../data/models/stage_result.dart';
import '../../game/quiz_controller.dart';
import '../widgets/stat_row.dart';
import 'final_result_screen.dart';
import 'stage_intro_screen.dart';

class StageResultScreen extends StatelessWidget {
  const StageResultScreen({super.key, required this.result});

  final StageResult result;

  @override
  Widget build(BuildContext context) {
    final QuizController controller = context.read<QuizController>();
    final bool isArabic = context.watch<LocaleController>().isArabic;
    final l10n = context.l10n;
    final bool passed = result.passed;
    final bool completedAll =
        passed && result.stageNumber >= GameConstants.totalStages;

    final String encouragement = passed
        ? (isArabic ? 'واصلوا هكذا، أحسنتم!' : 'Keep it up. Well done!')
        : (isArabic
            ? 'قوموا بتطوير معلوماتكم، وحاولوا مرة أخرى.'
            : 'Keep learning and improving. Try again!');

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l10n.stageLabel(result.stageNumber)),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: passed
                      ? AppColors.correctGreen.withOpacity(0.1)
                      : AppColors.wrongRed.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: passed ? AppColors.correctGreen : AppColors.wrongRed,
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      passed ? Icons.check_circle : Icons.cancel,
                      size: 56,
                      color:
                          passed ? AppColors.correctGreen : AppColors.wrongRed,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      passed ? l10n.stagePassed : l10n.stageFailedRetry,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: passed
                                ? AppColors.correctGreen
                                : AppColors.wrongRed,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      encouragement,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      StatRow(
                        emoji: '✅',
                        label: l10n.correctCount,
                        value: '${result.correctCount}',
                      ),
                      const Divider(),
                      StatRow(
                        emoji: '❌',
                        label: l10n.wrongCount,
                        value: '${result.wrongCount}',
                      ),
                      const Divider(),
                      StatRow(
                        emoji: '⏱️',
                        label: l10n.timeoutCount,
                        value: '${result.timeoutCount}',
                      ),
                      const Divider(),
                      StatRow(
                        emoji: '⏳',
                        label: l10n.durationLabel,
                        value: TimeFormatter.formatMmSs(result.durationSeconds),
                      ),
                      const Divider(),
                      StatRow(
                        emoji: '⭐',
                        label: l10n.stageScore,
                        value: '${result.score}',
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () {
                  if (completedAll) {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => const FinalResultScreen(),
                      ),
                    );
                  } else {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => const StageIntroScreen(),
                      ),
                    );
                  }
                },
                child: Text(
                  completedAll
                      ? l10n.finalEvaluation
                      : passed
                          ? l10n.nextStage
                          : l10n.retryStage,
                ),
              ),
              if (!passed && controller.progress.totalScore > 0) ...[
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => const FinalResultScreen(),
                      ),
                    );
                  },
                  child: Text(l10n.finalEvaluation),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
