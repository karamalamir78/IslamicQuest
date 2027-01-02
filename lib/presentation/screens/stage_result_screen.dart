import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/game_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/localization/locale_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/time_formatter.dart';
import '../../data/models/stage_result.dart';
import '../../game/quiz_controller.dart';
import '../../data/services/audio_service.dart';
import '../widgets/stat_row.dart';
import 'final_result_screen.dart';
import 'stage_intro_screen.dart';

class StageResultScreen extends StatefulWidget {
  const StageResultScreen({super.key, required this.result});

  final StageResult result;

  @override
  State<StageResultScreen> createState() => _StageResultScreenState();
}

class _StageResultScreenState extends State<StageResultScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final audio = context.read<AudioService>();
      if (widget.result.passed) {
        audio.playStagePassVoice();
      } else {
        audio.playStageFailVoice();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final StageResult result = widget.result;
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
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                          color: passed
                              ? AppColors.correctGreen
                              : AppColors.wrongRed,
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
                  const SizedBox(height: 16),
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
          if (passed) const _StageCelebration(),
        ],
      ),
    );
  }
}

/// A short, offline celebration burst entering from the top and bottom edges.
class _StageCelebration extends StatefulWidget {
  const _StageCelebration();

  @override
  State<_StageCelebration> createState() => _StageCelebrationState();
}

class _StageCelebrationState extends State<_StageCelebration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..forward();

  static const List<double> _horizontal = [
    0.04, 0.17, 0.31, 0.46, 0.61, 0.76, 0.91,
    0.10, 0.25, 0.40, 0.56, 0.71, 0.86, 0.96,
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final double width = constraints.maxWidth;
                final double height = constraints.maxHeight;
                return Stack(
                  clipBehavior: Clip.none,
                  children: List.generate(_horizontal.length, (index) {
                    final bool fromTop = index.isEven;
                    final double delay = (index % 7) * 0.055;
                    final double raw = ((_controller.value - delay) / (1 - delay))
                        .clamp(0.0, 1.0);
                    final double eased = Curves.easeOutCubic.transform(raw);
                    final double y = fromTop
                        ? -36 + eased * (height + 72)
                        : height + 36 - eased * (height + 72);
                    final double x = width * _horizontal[index];
                    final double opacity = raw < 0.12
                        ? raw / 0.12
                        : raw > 0.82
                            ? (1 - raw) / 0.18
                            : 1.0;
                    final bool heart = index % 3 == 0;
                    final Widget particle = heart
                        ? const Icon(
                            Icons.favorite,
                            color: Color(0xFFE53945),
                            size: 27,
                            shadows: [Shadow(color: Colors.black26, blurRadius: 5)],
                          )
                        : Text(
                            index.isEven ? '🎉' : '🎊',
                            style: const TextStyle(fontSize: 27),
                          );
                    return Positioned(
                      left: x - 16,
                      top: y,
                      child: Opacity(
                        opacity: opacity.clamp(0.0, 1.0),
                        child: Transform.rotate(
                          angle: (index.isEven ? 1 : -1) * eased * 1.8,
                          child: particle,
                        ),
                      ),
                    );
                  }),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
