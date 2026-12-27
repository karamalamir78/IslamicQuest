class Question {
  const Question({
    required this.questionAr,
    required this.questionEn,
    required this.correctAr,
    required this.correctEn,
    required this.wrongAr,
    required this.wrongEn,
    required this.explanationAr,
    required this.explanationEn,
    this.sourceLink = '',
  });

  final String questionAr;
  final String questionEn;
  final String correctAr;
  final String correctEn;
  final List<String> wrongAr;
  final List<String> wrongEn;
  final String explanationAr;
  final String explanationEn;
  final String sourceLink;

  factory Question.fromJson(Map<String, dynamic> json) {
    String readText(dynamic value) => value is String ? value.trim() : '';
    List<String> readList(dynamic value) => value is List
        ? value.whereType<String>().map((item) => item.trim()).toList()
        : <String>[];

    return Question(
      questionAr: readText(json['q']),
      questionEn: readText(json['q_en']),
      correctAr: readText(json['c']),
      correctEn: readText(json['c_en']),
      wrongAr: readList(json['w']),
      wrongEn: readList(json['w_en']),
      explanationAr: readText(json['e']),
      explanationEn: readText(json['e_en']),
      sourceLink: readText(json['source']),
    );
  }

  /// Maps the documented IslamicQuizAPI schema:
  /// { q, link, answers: [{ answer, t }], category, topic }.
  factory Question.fromApiJson(Map<String, dynamic> json) {
    final rawAnswers = json['answers'];
    final answers = rawAnswers is List
        ? rawAnswers
            .whereType<Map>()
            .map((answer) => Map<String, dynamic>.from(answer))
            .toList(growable: false)
        : const <Map<String, dynamic>>[];

    final correct = answers.where((answer) => _isCorrect(answer['t'])).toList();
    final wrong = answers.where((answer) => !_isCorrect(answer['t'])).toList();

    String answerText(Map<String, dynamic> answer) {
      final value = answer['answer'];
      return value is String ? value.trim() : '';
    }

    final correctAr = correct.length == 1 ? answerText(correct.first) : '';
    final wrongAr = wrong
        .map(answerText)
        .where((answer) => answer.isNotEmpty)
        .toList(growable: false);

    final questionAr = (json['q'] is String ? json['q'] as String : '').trim();
    final questionEn =
        (json['q_en'] is String ? json['q_en'] as String : '').trim();
    final correctEn =
        (json['c_en'] is String ? json['c_en'] as String : '').trim();
    final rawWrongEn = json['w_en'];
    final parsedWrongEn = rawWrongEn is List
        ? rawWrongEn.whereType<String>().map((value) => value.trim()).toList()
        : <String>[];
    final hasUsableEnglishWrong = parsedWrongEn.length == wrongAr.length &&
        parsedWrongEn.every((answer) => answer.isNotEmpty);

    return Question(
      questionAr: questionAr,
      questionEn: questionEn,
      correctAr: correctAr,
      correctEn: correctEn.isEmpty ? correctAr : correctEn,
      wrongAr: wrongAr,
      wrongEn: hasUsableEnglishWrong ? parsedWrongEn : wrongAr,
      explanationAr:
          (json['explanation'] is String ? json['explanation'] as String : '')
              .trim(),
      explanationEn:
          (json['explanation_en'] is String ? json['explanation_en'] as String : '')
              .trim(),
      sourceLink: (json['link'] is String ? json['link'] as String : '').trim(),
    );
  }

  static bool _isCorrect(dynamic value) {
    if (value is num) return value == 1;
    return value?.toString().trim() == '1';
  }

  bool get isValidForQuiz {
    if (questionAr.isEmpty || correctAr.isEmpty || wrongAr.length < 2) {
      return false;
    }
    final options = [correctAr, ...wrongAr];
    if (options.any((answer) => answer.trim().isEmpty)) return false;
    return options.toSet().length == options.length;
  }

  String questionText(bool isArabic) =>
      isArabic || questionEn.isEmpty ? questionAr : questionEn;
  String correctText(bool isArabic) =>
      isArabic || correctEn.isEmpty ? correctAr : correctEn;
  List<String> wrongTexts(bool isArabic) =>
      isArabic || wrongEn.isEmpty ? wrongAr : wrongEn;
  String explanationText(bool isArabic) =>
      isArabic || explanationEn.isEmpty ? explanationAr : explanationEn;
}
