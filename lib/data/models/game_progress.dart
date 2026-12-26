import '../../core/constants/game_constants.dart';

class GameProgress {
  const GameProgress({
    required this.currentStage,
    required this.poolIndexByCategory,
    required this.totalScore,
    required this.completedAllStages,
  });

  final int currentStage;
  final Map<String, int> poolIndexByCategory;
  final int totalScore;
  final bool completedAllStages;

  factory GameProgress.initial() {
    final Map<String, int> indices = {
      for (final category in GameConstants.categories) category.id: 0,
    };
    return GameProgress(
      currentStage: 1,
      poolIndexByCategory: indices,
      totalScore: 0,
      completedAllStages: false,
    );
  }

  int poolIndexFor(String categoryId) => poolIndexByCategory[categoryId] ?? 0;

  GameProgress copyWith({
    int? currentStage,
    Map<String, int>? poolIndexByCategory,
    int? totalScore,
    bool? completedAllStages,
  }) {
    return GameProgress(
      currentStage: currentStage ?? this.currentStage,
      poolIndexByCategory:
          poolIndexByCategory ?? Map<String, int>.from(this.poolIndexByCategory),
      totalScore: totalScore ?? this.totalScore,
      completedAllStages: completedAllStages ?? this.completedAllStages,
    );
  }
}
