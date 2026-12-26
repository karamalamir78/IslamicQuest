import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../game/quiz_controller.dart';

class FeedbackOverlay extends StatelessWidget {
  const FeedbackOverlay({
    super.key,
    required this.feedbackType,
    required this.message,
  });

  final FeedbackType feedbackType;
  final String message;

  @override
  Widget build(BuildContext context) {
    final Color circleColor = switch (feedbackType) {
      FeedbackType.correct => AppColors.correctGreen,
      FeedbackType.wrong => AppColors.wrongRed,
      FeedbackType.timeout => AppColors.timeoutAmber,
      FeedbackType.none => Colors.transparent,
    };

    final IconData iconData = switch (feedbackType) {
      FeedbackType.timeout => Icons.schedule,
      FeedbackType.correct || FeedbackType.wrong => Icons.close,
      FeedbackType.none => Icons.close,
    };

    return Positioned.fill(
      child: IgnorePointer(
        child: Container(
          color: AppColors.ink.withValues(alpha: 0.35),
          child: Center(
            child: AnimatedScale(
              scale: feedbackType == FeedbackType.none ? 0.6 : 1.0,
              duration: const Duration(milliseconds: 180),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: circleColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.ink.withValues(alpha: 0.25),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                    child: Icon(
                      iconData,
                      size: 56,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      message,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: circleColor,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
