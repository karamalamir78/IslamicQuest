import '../../core/constants/game_constants.dart';

class StageResult {
  const StageResult({
    required this.stageNumber,
    required this.categoryId,
    required this.poolIndex,
    required this.correctCount,
    required this.wrongCount,
    required this.timeoutCount,
    required this.durationSeconds,
    required this.score,
  });

  final int stageNumber;
  final String categoryId;
  final int poolIndex;
  final int correctCount;
  final int wrongCount;
  final int timeoutCount;
  final int durationSeconds;
  final int score;

  bool get passed => correctCount >= GameConstants.passThresholdForStage(stageNumber);
}
