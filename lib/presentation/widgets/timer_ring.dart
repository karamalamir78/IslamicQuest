import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class TimerRing extends StatelessWidget {
  const TimerRing({
    super.key,
    required this.secondsRemaining,
    required this.totalSeconds,
  });

  final int secondsRemaining;
  final int totalSeconds;

  @override
  Widget build(BuildContext context) {
    final double progress = totalSeconds > 0
        ? (secondsRemaining / totalSeconds).clamp(0.0, 1.0)
        : 0.0;

    final Color ringColor = secondsRemaining <= 5
        ? AppColors.wrongRed
        : secondsRemaining <= 10
            ? AppColors.gold
            : AppColors.white;

    return SizedBox(
      width: 46,
      height: 46,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: progress,
            strokeWidth: 3.5,
            backgroundColor: AppColors.white.withValues(alpha: 0.25),
            valueColor: AlwaysStoppedAnimation<Color>(ringColor),
          ),
          Center(
            child: Text(
              '$secondsRemaining',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
