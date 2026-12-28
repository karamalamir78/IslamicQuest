import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/game_constants.dart';
import '../models/game_progress.dart';

class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static const String _keyCurrentStage = 'current_stage';
  static const String _keyPoolIndices = 'current_pool_index';
  static const String _keyTotalScore = 'total_score';
  static const String _keyLanguageCode = 'language_code';
  static const String _keySoundEnabled = 'sound_enabled';
  static const String _keyMusicEnabled = 'music_enabled';
  static const String _keyCompletedAll = 'completed_all_stages';

  String? getLanguageCode() => _prefs.getString(_keyLanguageCode);

  Future<void> setLanguageCode(String code) async {
    await _prefs.setString(_keyLanguageCode, code);
  }

  bool isSoundEnabled() => _prefs.getBool(_keySoundEnabled) ?? true;

  Future<void> setSoundEnabled(bool enabled) async {
    await _prefs.setBool(_keySoundEnabled, enabled);
  }

  bool isMusicEnabled() => _prefs.getBool(_keyMusicEnabled) ?? true;

  Future<void> setMusicEnabled(bool enabled) async {
    await _prefs.setBool(_keyMusicEnabled, enabled);
  }

  GameProgress loadProgress() {
    final int stage = (_prefs.getInt(_keyCurrentStage) ?? 1).clamp(
      1,
      GameConstants.totalStages,
    );
    final int totalScore = _prefs.getInt(_keyTotalScore) ?? 0;
    final bool completedAll = _prefs.getBool(_keyCompletedAll) ?? false;

    final Map<String, int> indices = {
      for (final category in GameConstants.categories) category.id: 0,
    };
    final String? rawMap = _prefs.getString(_keyPoolIndices);
    if (rawMap != null && rawMap.isNotEmpty) {
      try {
        final Map<String, dynamic> decoded =
            jsonDecode(rawMap) as Map<String, dynamic>;
        for (final entry in decoded.entries) {
          if (indices.containsKey(entry.key) && entry.value is int) {
            indices[entry.key] = (entry.value as int) % GameConstants.categories.firstWhere((category) => category.id == entry.key).pools.length;
          }
        }
      } catch (_) {
        // Fall back to default 0 indices on malformed storage data.
      }
    }

    return GameProgress(
      currentStage: stage,
      poolIndexByCategory: indices,
      totalScore: totalScore,
      completedAllStages: completedAll,
    );
  }

  Future<void> saveProgress(GameProgress progress) async {
    await _prefs.setInt(_keyCurrentStage, progress.currentStage);
    await _prefs.setInt(_keyTotalScore, progress.totalScore);
    await _prefs.setBool(_keyCompletedAll, progress.completedAllStages);
    await _prefs.setString(
      _keyPoolIndices,
      jsonEncode(progress.poolIndexByCategory),
    );
  }

  Future<void> resetProgress() async {
    await _prefs.remove(_keyCurrentStage);
    await _prefs.remove(_keyPoolIndices);
    await _prefs.remove(_keyTotalScore);
    await _prefs.remove(_keyCompletedAll);
  }
}
