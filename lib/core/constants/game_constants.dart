class CategoryMeta {
  const CategoryMeta({required this.id, required this.pools});
  final String id;
  final List<String> pools;
}

class GameConstants {
  GameConstants._();
  static const int questionsPerStage = 20;
  static const int passThreshold = 12;

  static int passThresholdForStage(int stageNumber) {
    if (stageNumber <= 5) return 12;
    if (stageNumber <= 10) return 14;
    if (stageNumber <= 20) return 16;
    if (stageNumber <= 30) return 18;
    if (stageNumber <= 40) return 19;
    return 20;
  }
  static const int questionTimeSeconds = 20;
  static const int pointsPerCorrectAnswer = 10;
  static const Duration feedbackAdvanceDelay = Duration(milliseconds: 1500);
  static const List<CategoryMeta> categories = [
    CategoryMeta(id: 'general_knowledge_01', pools: ['general_knowledge_all.json']),
    CategoryMeta(id: 'general_knowledge_02', pools: ['general_knowledge_all.json']),
    CategoryMeta(id: 'general_knowledge_03', pools: ['general_knowledge_all.json']),
    CategoryMeta(id: 'general_knowledge_04', pools: ['general_knowledge_all.json']),
    CategoryMeta(id: 'general_knowledge_05', pools: ['general_knowledge_all.json']),
    CategoryMeta(id: 'general_knowledge_06', pools: ['general_knowledge_all.json']),
    CategoryMeta(id: 'general_knowledge_07', pools: ['general_knowledge_all.json']),
    CategoryMeta(id: 'general_knowledge_08', pools: ['general_knowledge_all.json']),
    CategoryMeta(id: 'general_knowledge_09', pools: ['general_knowledge_all.json']),
    CategoryMeta(id: 'general_knowledge_10', pools: ['general_knowledge_all.json']),
    CategoryMeta(id: 'general_knowledge_11', pools: ['general_knowledge_all.json']),
    CategoryMeta(id: 'general_knowledge_12', pools: ['general_knowledge_all.json']),
    CategoryMeta(id: 'general_knowledge_13', pools: ['general_knowledge_all.json']),
    CategoryMeta(id: 'general_knowledge_14', pools: ['general_knowledge_all.json']),
    CategoryMeta(id: 'general_knowledge_15', pools: ['general_knowledge_all.json']),
    CategoryMeta(id: 'general_knowledge_16', pools: ['general_knowledge_all.json']),
    CategoryMeta(id: 'general_knowledge_17', pools: ['general_knowledge_all.json']),
    CategoryMeta(id: 'general_knowledge_18', pools: ['general_knowledge_all.json']),
    CategoryMeta(id: 'general_knowledge_19', pools: ['general_knowledge_all.json']),
    CategoryMeta(id: 'general_knowledge_20', pools: ['general_knowledge_all.json']),
    CategoryMeta(id: 'general_knowledge_21', pools: ['general_knowledge_all.json']),
    CategoryMeta(id: 'general_knowledge_22', pools: ['general_knowledge_all.json']),
    CategoryMeta(id: 'general_knowledge_23', pools: ['general_knowledge_all.json']),
    CategoryMeta(id: 'general_knowledge_24', pools: ['general_knowledge_all.json']),
  ];
  static int get totalStages => categories.length;
  static int get maxTotalScore => totalStages * questionsPerStage * pointsPerCorrectAnswer;
}
