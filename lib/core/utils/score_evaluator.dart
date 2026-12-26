enum EvaluationTier {
  excellent,
  veryGood,
  good,
  average,
  weak,
}

class ScoreEvaluator {
  ScoreEvaluator._();

  static double percentage(int score, int maxScore) {
    if (maxScore <= 0) return 0;
    return (score / maxScore) * 100.0;
  }

  static EvaluationTier evaluate(int score, int maxScore) {
    final double pct = percentage(score, maxScore);
    if (pct >= 90) return EvaluationTier.excellent;
    if (pct >= 80) return EvaluationTier.veryGood;
    if (pct >= 70) return EvaluationTier.good;
    if (pct >= 50) return EvaluationTier.average;
    return EvaluationTier.weak;
  }
}
