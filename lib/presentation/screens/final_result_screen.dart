import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/game_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/score_evaluator.dart';
import '../../data/services/audio_service.dart';
import '../../game/quiz_controller.dart';
import 'home_screen.dart';

class FinalResultScreen extends StatefulWidget {
  const FinalResultScreen({super.key});

  @override
  State<FinalResultScreen> createState() => _FinalResultScreenState();
}

class _FinalResultScreenState extends State<FinalResultScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && context.read<QuizController>().progress.completedAllStages) {
        context.read<AudioService>().playAllStagesCompleteVoice();
      }
    });
  }

  String _tierLabel(AppLocalizations l10n, EvaluationTier tier) {
    switch (tier) {
      case EvaluationTier.excellent:
        return l10n.evalExcellent;
      case EvaluationTier.veryGood:
        return l10n.evalVeryGood;
      case EvaluationTier.good:
        return l10n.evalGood;
      case EvaluationTier.average:
        return l10n.evalAverage;
      case EvaluationTier.weak:
        return l10n.evalWeak;
    }
  }

  @override
  Widget build(BuildContext context) {
    final QuizController controller = context.watch<QuizController>();
    final l10n = context.l10n;
    final int totalScore = controller.progress.totalScore;
    final int maxScore = GameConstants.maxTotalScore;
    final double pct = ScoreEvaluator.percentage(totalScore, maxScore);
    final EvaluationTier tier = ScoreEvaluator.evaluate(totalScore, maxScore);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l10n.finalEvaluation),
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
                  border: Border.all(color: AppColors.gold, width: 2.5),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.workspace_premium,
                      size: 68,
                      color: AppColors.gold,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.totalScore,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$totalScore / $maxScore (${pct.toStringAsFixed(1)}%)',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: AppColors.deepGreen,
                                fontWeight: FontWeight.w800,
                              ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      _tierLabel(l10n, tier),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppColors.gold,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () async {
                  await controller.resetAllProgress();
                  if (!context.mounted) return;
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
                    (_) => false,
                  );
                },
                child: Text(l10n.playAgain),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
