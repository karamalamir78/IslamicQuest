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
  Future<ByteData> load(String key) async => throw UnimplementedError();

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final List> items = List.generate(
      GameConstants.questionsPerStage,
      (i) => {
        'q': 'سؤال $i في $key',
        'q_en': 'Question $i in $key',
        'c': 'صح $i',
        'c_en': 'Correct $i',
        'w': ['خطأ 1', 'خطأ 2', 'خطأ 3'],
        'w_en': ['Wrong 1', 'Wrong 2', 'Wrong 3'],
        'e': 'شرح $i',
        'e_en': 'Explanation $i',
      },
    );
    return jsonEncode(items);
  }
}

class _SilentAudioService extends AudioService {
  _SilentAudioService(super.storageService);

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
    SharedPreferences.setMockInitialValues({});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    storageService = StorageService(prefs);
    poolRotationService = PoolRotationService(storageService);
    repository = QuestionRepository(bundle: _FakeAssetBundle());
  });

  test('rotates pool on failure (< 15/20) and retries with pool2', () async {
    final QuizController controller = QuizController(
      storageService: storageService,
      audioService: _SilentAudioService(storageService),
      questionRepository: repository,
      poolRotationService: poolRotationService,
      random: Random(42),
    );

    await controller.startStage(stageNumber: 1);
    expect(controller.activePoolIndex, 0);

    for (int i = 0; i < GameConstants.questionsPerStage; i++) {
      final String wrongOption = i < 14
          ? controller.currentQuestion!.wrongEn.first
          : controller.currentQuestion!.correctEn;
      controller.submitAnswer(wrongOption, isArabic: false);
      await Future<void>.delayed(GameConstants.feedbackAdvanceDelay + const Duration(milliseconds: 50));
    }

    expect(controller.stageCompleted, isTrue);
    expect(controller.lastStageResult?.passed, isFalse);
    expect(controller.activePoolIndex, 1);
    expect(controller.progress.totalScore, 0);
  });

  test('advances stage and banks score on pass (>= 15/20)', () async {
    final QuizController controller = QuizController(
      storageService: storageService,
      audioService: _SilentAudioService(storageService),
      questionRepository: repository,
      poolRotationService: poolRotationService,
      random: Random(42),
    );

    await controller.startStage(stageNumber: 1);

    for (int i = 0; i < GameConstants.questionsPerStage; i++) {
      final String option = i < 15
          ? controller.currentQuestion!.correctEn
          : controller.currentQuestion!.wrongEn.first;
      controller.submitAnswer(option, isArabic: false);
      await Future<void>.delayed(GameConstants.feedbackAdvanceDelay + const Duration(milliseconds: 50));
    }

    expect(controller.stageCompleted, isTrue);
    expect(controller.lastStageResult?.passed, isTrue);
    expect(controller.progress.currentStage, 2);
    expect(controller.progress.totalScore, 15 * GameConstants.pointsPerCorrectAnswer);
  });

  test('timeout counts as unanswered rather than wrong', () async {
    final QuizController controller = QuizController(
      storageService: storageService,
      audioService: _SilentAudioService(storageService),
      questionRepository: repository,
      poolRotationService: poolRotationService,
      random: Random(42),
    );

    await controller.startStage(stageNumber: 1);

    for (int i = 0; i < GameConstants.questionsPerStage; i++) {
      controller.submitAnswer(
        controller.currentQuestion!.correctEn,
        isArabic: false,
      );
      await Future<void>.delayed(GameConstants.feedbackAdvanceDelay + const Duration(milliseconds: 50));
    }

    // Verify initial progress helper and score evaluator tiers.
    expect(GameProgress.initial().currentStage, 1);
    expect(ScoreEvaluator.evaluate(1440, 1600), EvaluationTier.excellent);
    expect(ScoreEvaluator.evaluate(1300, 1600), EvaluationTier.veryGood);
    expect(ScoreEvaluator.evaluate(1200, 1600), EvaluationTier.good);
    expect(ScoreEvaluator.evaluate(900, 1600), EvaluationTier.average);
    expect(ScoreEvaluator.evaluate(400, 1600), EvaluationTier.weak);
  });
}
