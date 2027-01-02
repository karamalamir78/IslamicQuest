import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../core/constants/game_constants.dart';
import '../data/models/game_progress.dart';
import '../data/models/pool.dart';
import '../data/models/question.dart';
import '../data/models/stage_result.dart';
import '../data/repositories/question_repository.dart';
import '../data/services/audio_service.dart';
import '../data/services/pool_rotation_service.dart';
import '../data/services/storage_service.dart';

enum FeedbackType {
  none,
  correct,
  wrong,
  timeout,
}

class QuizController extends ChangeNotifier {
  QuizController({
    required StorageService storageService,
    required AudioService audioService,
    required QuestionRepository questionRepository,
    required PoolRotationService poolRotationService,
    Random? random,
    Duration feedbackAdvanceDelay = GameConstants.feedbackAdvanceDelay,
  })  : _feedbackAdvanceDelay = feedbackAdvanceDelay,
        _storageService = storageService,
        _audioService = audioService,
        _questionRepository = questionRepository,
        _poolRotationService = poolRotationService,
        _random = random ?? Random();

  final StorageService _storageService;
  final AudioService _audioService;
  final QuestionRepository _questionRepository;
  final PoolRotationService _poolRotationService;
  final Random _random;
  final Duration _feedbackAdvanceDelay;

  Timer? _questionTimer;
  Timer? _feedbackTimer;
  Stopwatch? _stageStopwatch;

  GameProgress _progress = GameProgress.initial();
  QuestionPool? _currentPool;
  List<Question> _questions = const [];
  List<String> _shuffledOptionsAr = const [];
  List<String> _shuffledOptionsEn = const [];

  int _currentQuestionIndex = 0;
  int _secondsRemaining = GameConstants.questionTimeSeconds;
  int _correctCount = 0;
  int _wrongCount = 0;
  int _timeoutCount = 0;
  int _stageScore = 0;

  bool _isLoading = false;
  bool _isLocked = false;
  bool _stageCompleted = false;
  String? _errorMessage;
  String? _selectedOption;
  FeedbackType _feedbackType = FeedbackType.none;
  StageResult? _lastStageResult;

  GameProgress get progress => _progress;
  int get currentStageNumber => _progress.currentStage;
  CategoryMeta get currentCategory =>
      GameConstants.categories[currentStageNumber - 1];
  int get activePoolIndex =>
      _poolRotationService.currentPoolIndex(_progress, currentCategory.id);

  List<Question> get questions => _questions;
  int get currentQuestionIndex => _currentQuestionIndex;
  Question? get currentQuestion =>
      _currentQuestionIndex < _questions.length
          ? _questions[_currentQuestionIndex]
          : null;

  List<String> shuffledOptions({required bool isArabic}) =>
      isArabic ? _shuffledOptionsAr : _shuffledOptionsEn;

  int get secondsRemaining => _secondsRemaining;
  int get correctCount => _correctCount;
  int get wrongCount => _wrongCount;
  int get timeoutCount => _timeoutCount;
  int get stageScore => _stageScore;
  bool get isLoading => _isLoading;
  bool get isLocked => _isLocked;
  bool get stageCompleted => _stageCompleted;
  String? get errorMessage => _errorMessage;
  String? get selectedOption => _selectedOption;
  FeedbackType get feedbackType => _feedbackType;
  StageResult? get lastStageResult => _lastStageResult;

  void loadProgress() {
    _progress = _storageService.loadProgress();
    notifyListeners();
  }

  Future<void> startStage({int? stageNumber}) async {
    _cancelTimers();
    _errorMessage = null;
    _isLoading = true;
    _stageCompleted = false;
    _lastStageResult = null;
    _feedbackType = FeedbackType.none;
    _selectedOption = null;
    _isLocked = false;
    notifyListeners();

    final int targetStage = (stageNumber ?? _progress.currentStage).clamp(
      1,
      GameConstants.totalStages,
    );
    if (targetStage != _progress.currentStage) {
      _progress = _progress.copyWith(currentStage: targetStage);
      await _storageService.saveProgress(_progress);
    }

    final CategoryMeta category = GameConstants.categories[targetStage - 1];
    final int poolIndex =
        _poolRotationService.currentPoolIndex(_progress, category.id);

    try {
      final QuestionPool pool = await _questionRepository.loadPool(
        categoryId: category.id,
        poolIndex: poolIndex,
      );

      _currentPool = pool;
      _questions = List<Question>.from(pool.questions);
      _currentQuestionIndex = 0;
      _correctCount = 0;
      _wrongCount = 0;
      _timeoutCount = 0;
      _stageScore = 0;

      _prepareOptionsForCurrentQuestion();
      _stageStopwatch = Stopwatch()..start();
      _isLoading = false;
      notifyListeners();

      _startQuestionTimer();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  void submitAnswer(String chosenOption, {required bool isArabic}) {
    if (_isLocked || _stageCompleted || currentQuestion == null) return;

    _questionTimer?.cancel();
    _isLocked = true;
    _selectedOption = chosenOption;

    final Question question = currentQuestion!;
    final String correctText = question.correctText(isArabic);
    final bool isCorrect = chosenOption == correctText;

    if (isCorrect) {
      _correctCount += 1;
      _stageScore += GameConstants.pointsPerCorrectAnswer;
      _feedbackType = FeedbackType.correct;
      unawaited(_audioService.playCorrect());
    } else {
      _wrongCount += 1;
      _feedbackType = FeedbackType.wrong;
      unawaited(_audioService.playWrong());
    }

    notifyListeners();
    _scheduleAdvance();
  }

  void _onQuestionTimeout() {
    if (_isLocked || _stageCompleted) return;

    _isLocked = true;
    _selectedOption = null;
    _timeoutCount += 1;
    _feedbackType = FeedbackType.timeout;
    unawaited(_audioService.playTimeout());
    notifyListeners();

    _scheduleAdvance();
  }

  void _startQuestionTimer() {
    _questionTimer?.cancel();
    _secondsRemaining = GameConstants.questionTimeSeconds;
    notifyListeners();

    _questionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 1) {
        _secondsRemaining -= 1;
        notifyListeners();
      } else {
        _secondsRemaining = 0;
        timer.cancel();
        _onQuestionTimeout();
      }
    });
  }

  void _scheduleAdvance() {
    _feedbackTimer?.cancel();
    _feedbackTimer = Timer(_feedbackAdvanceDelay, () {
      _advanceQuestionOrFinishStage();
    });
  }

  void _advanceQuestionOrFinishStage() {
    if (_currentQuestionIndex + 1 < _questions.length) {
      _currentQuestionIndex += 1;
      _feedbackType = FeedbackType.none;
      _selectedOption = null;
      _isLocked = false;
      _prepareOptionsForCurrentQuestion();
      notifyListeners();
      _startQuestionTimer();
    } else {
      unawaited(_finishStage());
    }
  }

  Future<void> _finishStage() async {
    _cancelTimers();
    _stageStopwatch?.stop();
    final int elapsedSeconds = _stageStopwatch?.elapsed.inSeconds ?? 0;

    final CategoryMeta category = currentCategory;
    final int poolIndex = _currentPool?.poolIndex ?? activePoolIndex;

    final StageResult result = StageResult(
      stageNumber: currentStageNumber,
      categoryId: category.id,
      poolIndex: poolIndex,
      correctCount: _correctCount,
      wrongCount: _wrongCount,
      timeoutCount: _timeoutCount,
      durationSeconds: elapsedSeconds,
      score: _stageScore,
    );

    _lastStageResult = result;
    _stageCompleted = true;

    if (result.passed) {
      final int updatedTotalScore = _progress.totalScore + _stageScore;
      final bool isFinalStage =
          currentStageNumber >= GameConstants.totalStages;
      final int nextStage = isFinalStage
          ? GameConstants.totalStages
          : currentStageNumber + 1;

      _progress = _progress.copyWith(
        currentStage: nextStage,
        totalScore: updatedTotalScore,
        completedAllStages: isFinalStage ? true : _progress.completedAllStages,
      );
      await _storageService.saveProgress(_progress);
      unawaited(_audioService.playStagePass());
    } else {
      // Rotate pool on failure so retry uses the alternate 20-question pool.
      _progress = await _poolRotationService.rotatePool(
        _progress,
        category.id,
      );
      unawaited(_audioService.playStageFail());
    }

    notifyListeners();
  }

  Future<void> resetAllProgress() async {
    _cancelTimers();
    await _storageService.resetProgress();
    _progress = GameProgress.initial();
    _lastStageResult = null;
    _stageCompleted = false;
    _feedbackType = FeedbackType.none;
    _selectedOption = null;
    _isLocked = false;
    notifyListeners();
  }

  void _prepareOptionsForCurrentQuestion() {
    final Question? question = currentQuestion;
    if (question == null) {
      _shuffledOptionsAr = const [];
      _shuffledOptionsEn = const [];
      return;
    }

    final List<int> indices = List<int>.generate(
      1 + question.wrongAr.length,
      (i) => i,
    )..shuffle(_random);

    final List<String> allAr = [question.correctAr, ...question.wrongAr];
    final List<String> allEn = [question.correctEn, ...question.wrongEn];

    _shuffledOptionsAr = [
      for (final idx in indices)
        if (idx < allAr.length) allAr[idx],
    ];
    _shuffledOptionsEn = [
      for (final idx in indices)
        if (idx < allEn.length) allEn[idx],
    ];
  }

  void _cancelTimers() {
    _questionTimer?.cancel();
    _feedbackTimer?.cancel();
    _questionTimer = null;
    _feedbackTimer = null;
  }

  @override
  void dispose() {
    _cancelTimers();
    super.dispose();
  }
}
