import 'dart:convert';
import 'package:flutter/services.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/game_constants.dart';
import '../models/pool.dart';
import '../models/question.dart';

class QuestionRepository {
  QuestionRepository({AssetBundle? bundle})
      : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final Map<String, List<Question>> _cache = {};

  Future<QuestionPool> loadPool({
    required String categoryId,
    required int poolIndex,
  }) async {
    final CategoryMeta category = GameConstants.categories.firstWhere(
      (c) => c.id == categoryId,
      orElse: () => GameConstants.categories.first,
    );
    final int safeIndex = poolIndex % category.pools.length;
    final String fileName = category.pools[safeIndex];
    final String assetPath = '${AppConstants.questionsAssetPrefix}$fileName';

    final List<Question> questions = await _loadQuestionsFromAsset(assetPath);
    return QuestionPool(
      categoryId: category.id,
      poolIndex: safeIndex,
      assetFile: fileName,
      questions: questions,
    );
  }

  Future<List<Question>> _loadQuestionsFromAsset(String assetPath) async {
    final List<Question>? cached = _cache[assetPath];
    if (cached != null) return cached;

    final String rawJson = await _bundle.loadString(assetPath);
    final List<dynamic> decoded = jsonDecode(rawJson) as List<dynamic>;
    final List<Question> questions = decoded
        .map((item) => Question.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);

    _cache[assetPath] = questions;
    return questions;
  }
}
