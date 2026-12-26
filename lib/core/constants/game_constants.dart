class CategoryMeta {
  const CategoryMeta({
    required this.id,
    required this.pools,
  });

  final String id;
  final List<String> pools;
}

class GameConstants {
  GameConstants._();

  static const int questionsPerStage = 20;
  static const int passThreshold = 15;
  static const int questionTimeSeconds = 20;
  static const int pointsPerCorrectAnswer = 10;
  static const int poolsPerCategory = 2;

  static const Duration feedbackAdvanceDelay = Duration(milliseconds: 1500);

  static const List<CategoryMeta> categories = [
    CategoryMeta(
      id: 'quran',
      pools: ['quran_pool1.json', 'quran_pool2.json'],
    ),
    CategoryMeta(
      id: 'hadith',
      pools: ['hadith_pool1.json', 'hadith_pool2.json'],
    ),
    CategoryMeta(
      id: 'seerah',
      pools: ['seerah_pool1.json', 'seerah_pool2.json'],
    ),
    CategoryMeta(
      id: 'companions',
      pools: ['companions_pool1.json', 'companions_pool2.json'],
    ),
    CategoryMeta(
      id: 'fiqh',
      pools: ['fiqh_pool1.json', 'fiqh_pool2.json'],
    ),
    CategoryMeta(
      id: 'aqeedah',
      pools: ['aqeedah_pool1.json', 'aqeedah_pool2.json'],
    ),
    CategoryMeta(
      id: 'prophets',
      pools: ['prophets_pool1.json', 'prophets_pool2.json'],
    ),
    CategoryMeta(
      id: 'pillars',
      pools: ['pillars_pool1.json', 'pillars_pool2.json'],
    ),
  ];

  static int get totalStages => categories.length;
  static int get maxTotalScore =>
      totalStages * questionsPerStage * pointsPerCorrectAnswer;
}
