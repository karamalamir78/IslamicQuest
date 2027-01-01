import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noorquest/core/constants/game_constants.dart';
import 'package:noorquest/core/utils/score_evaluator.dart';
import 'package:noorquest/data/models/game_progress.dart';
import 'package:noorquest/data/repositories/question_repository.dart';
import 'package:noorquest/data/services/audio_service.dart';
import 'package:noorquest/data/services/pool_rotation_service.dart';
import 'package:noorquest/data/services/storage_service.dart';
import 'package:noorquest/game/quiz_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    throw UnimplementedError('load is not used in unit tests: $key');
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final List<Map<String, dynamic>> items = <Map<String, dynamic>>[];
    for (int i = 0; i < GameConstants.totalStages * GameConstants.questionsPerStage; i++) {
      items.add(<String, dynamic>{
        'q': 'سؤال $i في $key',
        'q_en': 'Question $i in $key',
        'c': 'صح $i',
        'c_en': 'Correct $i',
        'w': <String>['خطأ 1', 'خطأ 2', 'خطأ 3'],
        'w_en': <String>['Wrong 1', 'Wrong 2', 'Wrong 3'],
        'e': 'شرح $i',
        'e_en': 'Explanation $i',
      });
    }
    return jsonEncode(items);
  }
}

class _SilentAudioService extends AudioService {
  // Keep the explicit constructor: AudioService exposes its storage dependency
  // as a private field-formal parameter from another library.
  // ignore: use_super_parameters
  _SilentAudioService(StorageService storageService)
      : super(storageService, player: null);

  @override
  Future<void> playCorrect() async {}
  @override
  Future<void> playWrong() async {}
  @override
  Future<void> playTimeout() async {}
  @override
  Future<void> playStagePass() async {}
  @override
  Future<void> playStageFail() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late StorageService storageService;
  late PoolRotationService poolRotationService;
  late QuestionRepository repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    storageService = StorageService(prefs);
    poolRotationService = PoolRotationService(storageService);
    repository = QuestionRepository(bundle: _FakeAssetBundle());
  });

  test('retries the same stage pool on failure (< 12/20)', () async {
    final QuizController controller = QuizController(
      storageService: storageService,
      audioService: _SilentAudioService(storageService),
      questionRepository: repository,
      poolRotationService: poolRotationService,
      random: Random(42),
      feedbackAdvanceDelay: const Duration(milliseconds: 1),
    );
    await controller.startStage(stageNumber: 1);
    expect(controller.activePoolIndex, 0);
    for (int i = 0; i < GameConstants.questionsPerStage; i++) {
      final String chosenOption = i < 9
          ? controller.currentQuestion!.wrongEn.first
          : controller.currentQuestion!.correctEn;
      controller.submitAnswer(chosenOption, isArabic: false);
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(controller.stageCompleted, isTrue);
    expect(controller.lastStageResult?.passed, isFalse);
    expect(controller.activePoolIndex, 1);
    expect(controller.progress.totalScore, 0);
    final firstAttempt = await repository.loadPool(
      categoryId: GameConstants.categories.first.id,
      poolIndex: 0,
    );
    final retryAttempt = await repository.loadPool(
      categoryId: GameConstants.categories.first.id,
      poolIndex: 1,
    );
    expect(firstAttempt.questions.first.questionAr, contains('سؤال 0'));
    expect(retryAttempt.questions.first.questionAr, contains('سؤال 20'));
    expect(
      retryAttempt.questions.map((question) => question.questionAr).toSet(),
      hasLength(GameConstants.questionsPerStage),
    );
    controller.dispose();
  });

  test('advances stage and banks score on pass (>= 12/20)', () async {
    final QuizController controller = QuizController(
      storageService: storageService,
      audioService: _SilentAudioService(storageService),
      questionRepository: repository,
      poolRotationService: poolRotationService,
      random: Random(42),
      feedbackAdvanceDelay: const Duration(milliseconds: 1),
    );
    await controller.startStage(stageNumber: 1);
    for (int i = 0; i < GameConstants.questionsPerStage; i++) {
      final String chosenOption = i < 12
          ? controller.currentQuestion!.correctEn
          : controller.currentQuestion!.wrongEn.first;
      controller.submitAnswer(chosenOption, isArabic: false);
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(controller.stageCompleted, isTrue);
    expect(controller.lastStageResult?.passed, isTrue);
    expect(controller.progress.currentStage, 2);
    expect(controller.progress.totalScore, 12 * GameConstants.pointsPerCorrectAnswer);
    controller.dispose();
  });

  test('loads a distinct 20-question slice for stage 2', () async {
    final QuizController controller = QuizController(
      storageService: storageService,
      audioService: _SilentAudioService(storageService),
      questionRepository: repository,
      poolRotationService: poolRotationService,
      random: Random(42),
      feedbackAdvanceDelay: const Duration(milliseconds: 1),
    );
    await controller.startStage(stageNumber: 2);
    expect(controller.currentQuestion, isNotNull);
    expect(controller.currentQuestion!.questionAr, contains('سؤال 20'));
    expect(controller.questions, hasLength(GameConstants.questionsPerStage));
    controller.dispose();
  });

  test('persists retry rotation counter across progress reloads', () async {
    final String categoryId = GameConstants.categories.first.id;
    final GameProgress initial = storageService.loadProgress();

    final GameProgress firstRetry =
        await poolRotationService.rotatePool(initial, categoryId);
    final GameProgress secondRetry =
        await poolRotationService.rotatePool(firstRetry, categoryId);

    expect(secondRetry.poolIndexFor(categoryId), 2);
    expect(storageService.loadProgress().poolIndexFor(categoryId), 2);
  });

  test('uses the requested pass threshold for each stage range', () {
    expect(GameConstants.passThresholdForStage(1), 12);
    expect(GameConstants.passThresholdForStage(5), 12);
    expect(GameConstants.passThresholdForStage(6), 14);
    expect(GameConstants.passThresholdForStage(10), 14);
    expect(GameConstants.passThresholdForStage(11), 16);
    expect(GameConstants.passThresholdForStage(20), 16);
    expect(GameConstants.passThresholdForStage(21), 18);
    expect(GameConstants.passThresholdForStage(30), 18);
    expect(GameConstants.passThresholdForStage(31), 19);
    expect(GameConstants.passThresholdForStage(40), 19);
    expect(GameConstants.passThresholdForStage(41), 20);
  });

  test('verifies initial progress and score evaluator tiers', () {
    expect(GameProgress.initial().currentStage, 1);
    expect(ScoreEvaluator.evaluate(1440, 1600), EvaluationTier.excellent);
    expect(ScoreEvaluator.evaluate(1300, 1600), EvaluationTier.veryGood);
    expect(ScoreEvaluator.evaluate(1200, 1600), EvaluationTier.good);
    expect(ScoreEvaluator.evaluate(900, 1600), EvaluationTier.average);
    expect(ScoreEvaluator.evaluate(400, 1600), EvaluationTier.weak);
  });
}
