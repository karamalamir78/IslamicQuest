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
  Map<String, int>? _apiCategoryIds;

  static const String _apiBase = 'https://islamicquiz.i8x.net/api';

  // Resolve IDs from /categories at runtime. The API's IDs are data, not
  // constants: hard-coding them previously mapped some stages to wrong topics.
  static const Map<String, List<String>> _categoryAliases = {
    'quran': ['tafseer', 'tafsir', 'التفسير'],
    'aqeedah': ['aqeedah', 'العقيدة'],
    'hadith': ['hadith', 'الحديث'],
    'fiqh': ['fiqh', 'الفقه'],
    'seerah': ['sira', 'seerah', 'السيرة النبوية'],
  };

  Future<QuestionPool> loadPool({
    required String categoryId,
    required int poolIndex,
  }) async {
    final CategoryMeta category = GameConstants.categories.firstWhere(
      (c) => c.id == categoryId,
      orElse: () => throw ArgumentError.value(
        categoryId,
        'categoryId',
        'Unknown question category',
      ),
    );
    if (category.pools.isEmpty) {
      throw StateError('No question pools configured for $categoryId');
    }
    // poolIndex is a retry rotation counter, not just a file index.
    // Categories may currently contain one asset file, so preserve the
    // counter and rotate through the validated questions within that file.
    final int safeIndex = poolIndex < 0 ? 0 : poolIndex;
    final String fileName =
        category.pools[safeIndex % category.pools.length];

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
    final validQuestions =
        questions.where((question) => question.isValidForQuiz).toList();
    final int stageNumber = int.tryParse(categoryId.split('_').last) ?? 1;
    final int requiredQuestions = GameConstants.questionsPerStage;
    final int baseStart =
        (stageNumber - 1) * GameConstants.questionsPerStage;
    if (validQuestions.length < GameConstants.totalStages * requiredQuestions) {
      throw StateError(
        'Insufficient valid questions for $categoryId. '
        'Expected at least ${GameConstants.totalStages * requiredQuestions}, '
        'found ${validQuestions.length}.',
      );
    }

    // On a failed attempt, move forward through the bank by one stage-sized
    // window. Wrap at the end while keeping all questions in this attempt
    // unique. This provides a genuinely different retry even with one asset.
    final int start =
        (baseStart + safeIndex * requiredQuestions) % validQuestions.length;
    final List<Question> rotatedQuestions = List<Question>.generate(
      requiredQuestions,
      (index) => validQuestions[(start + index) % validQuestions.length],
      growable: false,
    );
    return QuestionPool(
      categoryId: category.id,
      poolIndex: safeIndex,
      assetFile: fileName,
      questions: rotatedQuestions,
    );
  }

  Future<int?> _resolveApiCategoryId(String stageId) async {
    final aliases = _categoryAliases[stageId];
    if (aliases == null) return null;

    _apiCategoryIds ??= await _fetchApiCategories();
    final categories = _apiCategoryIds;
    if (categories == null) return null;

    for (final alias in aliases) {
      final id = categories[alias.trim().toLowerCase()];
      if (id != null) return id;
    }
    return null;
  }

  Future<Map<String, int>?> _fetchApiCategories() async {
    try {
      final response = await _client
          .get(
            Uri.parse('$_apiBase/categories'),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return null;

      final dynamic decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! List) return null;

      final result = <String, int>{};
      for (final item in decoded.whereType<Map>()) {
        final category = Map<String, dynamic>.from(item);
        final rawId = category['id'];
        final id = rawId is num ? rawId.toInt() : int.tryParse('$rawId');
        if (id == null) continue;

        for (final field in ['englishName', 'arabicName']) {
          final name = (category[field] as String? ?? '').trim().toLowerCase();
          if (name.isNotEmpty) result[name] = id;
        }
      }
      return result.isEmpty ? null : result;
    } catch (_) {
      return null;
    }
  }

  Future<List<Question>?> _loadQuestionsFromApi(
    String stageId,
    int page,
  ) async {
    final int? categoryId = await _resolveApiCategoryId(stageId);
    if (categoryId == null) return null;

    final String cacheKey = 'islamic_quiz_api_${categoryId}_$page';
    final cached = _cache[cacheKey];
    if (cached != null && cached.length >= GameConstants.questionsPerStage) {
      return cached;
    }

    // Local persistence is optional: a storage plugin failure must not prevent
    // online loading or crash the quiz. The in-memory cache still works.
    SharedPreferences? prefs;
    try {
      prefs = await SharedPreferences.getInstance();
      final String? saved = prefs.getString(cacheKey);
      if (saved != null) {
        try {
          final List<dynamic> decoded = jsonDecode(saved) as List<dynamic>;
          final questions = decoded
              .whereType<Map>()
              .map((item) => Question.fromApiJson(
                    Map<String, dynamic>.from(item),
                  ))
              .where((question) => question.isValidForQuiz)
              .toList(growable: false);
          if (questions.length >= GameConstants.questionsPerStage) {
            _cache[cacheKey] = questions;
            return questions;
          }
        } catch (_) {
          try {
            await prefs.remove(cacheKey);
          } catch (_) {
            // Ignore an unreadable or non-removable cache entry.
          }
        }
      }
    } catch (_) {
      prefs = null;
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
      final dynamic rawItems = decoded is List
          ? decoded
          : decoded is Map
              ? decoded['questions']
              : null;
      if (rawItems is! List) return null;

      final List<Map<String, dynamic>> rawQuestions = rawItems
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList(growable: false);
      final questions = rawQuestions
          .map(Question.fromApiJson)
          .where((question) => question.isValidForQuiz)
          .toList(growable: false);
      if (questions.length < GameConstants.questionsPerStage) return null;

      _cache[cacheKey] = questions;
      if (prefs != null) {
        try {
          await prefs.setString(cacheKey, jsonEncode(rawQuestions));
        } catch (_) {
          // Keep the valid in-memory result even if disk caching is unavailable.
        }
      }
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
