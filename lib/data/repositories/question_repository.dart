import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/game_constants.dart';
import '../models/pool.dart';
import '../models/question.dart';

class QuestionRepository {
  QuestionRepository({AssetBundle? bundle, http.Client? client})
      : _bundle = bundle ?? rootBundle,
        _client = client ?? http.Client();

  final AssetBundle _bundle;
  final http.Client _client;
  final Map<String, List<Question>> _cache = {};

  static const String _apiBase = 'https://islamicquiz.i8x.net/api';
  static const Map<String, int> _apiCategoryIds = {
    'quran': 1,
    'aqeedah': 2,
    'hadith': 3,
    'fiqh': 4,
    'seerah': 5,
    'companions': 5,
    'prophets': 5,
    'pillars': 4,
  };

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

    // Prefer source questions. A successful page is cached on-device for offline replay.
    final List<Question>? apiQuestions =
        await _loadQuestionsFromApi(categoryId, safeIndex + 1);
    if (apiQuestions != null &&
        apiQuestions.length >= GameConstants.questionsPerStage) {
      return QuestionPool(
        categoryId: category.id,
        poolIndex: safeIndex,
        assetFile: 'IslamicQuizAPI:$categoryId:${safeIndex + 1}',
        questions: apiQuestions.take(GameConstants.questionsPerStage).toList(),
      );
    }

    final String assetPath = '${AppConstants.questionsAssetPrefix}$fileName';
    final List<Question> questions = await _loadQuestionsFromAsset(assetPath);
    return QuestionPool(
      categoryId: category.id,
      poolIndex: safeIndex,
      assetFile: fileName,
      questions: questions,
    );
  }

  Future<List<Question>?> _loadQuestionsFromApi(
    String stageId,
    int page,
  ) async {
    final int? categoryId = _apiCategoryIds[stageId];
    if (categoryId == null) return null;
    final String cacheKey = 'islamic_quiz_api_${categoryId}_$page';

    final cached = _cache[cacheKey];
    if (cached != null && cached.length >= GameConstants.questionsPerStage) {
      return cached;
    }

    final prefs = await SharedPreferences.getInstance();
    final String? saved = prefs.getString(cacheKey);
    if (saved != null) {
      try {
        final List<dynamic> decoded = jsonDecode(saved) as List<dynamic>;
        final questions = decoded
            .map((item) => Question.fromApiJson(item as Map<String, dynamic>))
            .where((question) =>
                question.questionAr.isNotEmpty &&
                question.correctAr.isNotEmpty &&
                question.wrongAr.length >= 2)
            .toList(growable: false);
        if (questions.length >= GameConstants.questionsPerStage) {
          _cache[cacheKey] = questions;
          return questions;
        }
      } catch (_) {
        await prefs.remove(cacheKey);
      }
    }

    try {
      final uri = Uri.parse(
        '$_apiBase/categories/$categoryId/questions?page=$page&limit=${GameConstants.questionsPerStage}',
      );
      final response = await _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return null;

      final dynamic decoded = jsonDecode(utf8.decode(response.bodyBytes));
      final List<dynamic> items = decoded is List
          ? decoded
          : (decoded as Map<String, dynamic>)['questions'] as List<dynamic>? ??
              const [];
      final List<Map<String, dynamic>> rawQuestions = items
          .whereType<Map<String, dynamic>>()
          .toList(growable: false);
      final questions = rawQuestions
          .map(Question.fromApiJson)
          .where((question) =>
              question.questionAr.isNotEmpty &&
              question.correctAr.isNotEmpty &&
              question.wrongAr.length >= 2)
          .toList(growable: false);
      if (questions.length < GameConstants.questionsPerStage) return null;

      _cache[cacheKey] = questions;
      await prefs.setString(cacheKey, jsonEncode(rawQuestions));
      return questions;
    } catch (_) {
      return null;
    }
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

  void dispose() => _client.close();
}
