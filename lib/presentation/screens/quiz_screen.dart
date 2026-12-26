import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/game_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/localization/locale_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/question.dart';
import '../../data/services/audio_service.dart';
import '../../game/quiz_controller.dart';
import '../widgets/answer_button.dart';
import '../widgets/feedback_overlay.dart';
import '../widgets/question_card.dart';
import '../widgets/timer_ring.dart';
import 'stage_result_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  bool _navigatedToResult = false;
  int _lastHeartbeatSecond = -1;

  void _syncHeartbeat(QuizController controller) {
    final audio = context.read<AudioService>();
    if (controller.currentQuestion == null || controller.isLoading || controller.stageCompleted) {
      _lastHeartbeatSecond = -1;
      unawaited(audio.stopHeartbeat());
      return;
    }
    unawaited(audio.startHeartbeat());
    if (_lastHeartbeatSecond != controller.secondsRemaining) {
      _lastHeartbeatSecond = controller.secondsRemaining;
      unawaited(audio.setHeartbeatIntensity(controller.secondsRemaining));
    }
  }

  @override
  void dispose() {
    unawaited(context.read<AudioService>().stopHeartbeat());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isArabic = context.watch<LocaleController>().isArabic;
    final QuizController controller = context.watch<QuizController>();
    final l10n = context.l10n;

    if (controller.stageCompleted &&
        controller.lastStageResult != null &&
        !_navigatedToResult) {
      _navigatedToResult = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => StageResultScreen(result: controller.lastStageResult!),
          ),
        );
      });
    }

    final Question? question = controller.currentQuestion;
    final List<String> options = controller.shuffledOptions(isArabic: isArabic);
    _syncHeartbeat(controller);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          l10n.questionCounter(
            controller.currentQuestionIndex + 1,
            GameConstants.questionsPerStage,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: TimerRing(
              secondsRemaining: controller.secondsRemaining,
              totalSeconds: GameConstants.questionTimeSeconds,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: controller.isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.deepGreen),
              )
            : controller.errorMessage != null || question == null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 48,
                            color: AppColors.wrongRed,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.errorLoadingQuestions,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: controller.isLoading
                                  ? null
                                  : () {
                                      unawaited(context.read<AudioService>().playTap());
                                      controller.startStage();
                                    },
                              child: Text(l10n.retry),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              unawaited(context.read<AudioService>().playTap());
                              Navigator.of(context)
                                  .popUntil((route) => route.isFirst);
                            },
                            child: Text(l10n.backToHome),
                          ),
                        ],
                      ),
                    ),
                  )
                : Stack(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              flex: 4,
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 280),
                                transitionBuilder: (child, animation) =>
                                    FadeTransition(
                                  opacity: animation,
                                  child: child,
                                ),
                                child: QuestionCard(
                                  key: ValueKey<int>(
                                    controller.currentQuestionIndex,
                                  ),
                                  questionText:
                                      question.questionText(isArabic),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Expanded(
                              flex: 6,
                              child: ListView.separated(
                                itemCount: options.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (context, index) {
                                  final String option = options[index];
                                  final bool isSelected =
                                      controller.selectedOption == option;
                                  final bool isCorrect =
                                      option == question.correctText(isArabic);

                                  return AnswerButton(
                                    label: option,
                                    enabled: !controller.isLocked,
                                    showResult: controller.isLocked,
                                    isSelected: isSelected,
                                    isCorrect: isCorrect,
                                    onTap: () {
                                      unawaited(context.read<AudioService>().playSelect());
                                      controller.submitAnswer(
                                        option,
                                        isArabic: isArabic,
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (controller.feedbackType != FeedbackType.none)
                        FeedbackOverlay(
                          feedbackType: controller.feedbackType,
                          message: switch (controller.feedbackType) {
                            FeedbackType.correct => l10n.correctAnswer,
                            FeedbackType.wrong => l10n.wrongAnswer,
                            FeedbackType.timeout => l10n.timeoutLabel,
                            FeedbackType.none => '',
                          },
                        ),
                    ],
                  ),
      ),
    );
  }
}
