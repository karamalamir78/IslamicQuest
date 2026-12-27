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
    return Question(
      questionAr: json['q'] as String? ?? '',
      questionEn: json['q_en'] as String? ?? '',
      correctAr: json['c'] as String? ?? '',
      correctEn: json['c_en'] as String? ?? '',
      wrongAr: List<String>.from(json['w'] as List<dynamic>? ?? const []),
      wrongEn: List<String>.from(json['w_en'] as List<dynamic>? ?? const []),
      explanationAr: json['e'] as String? ?? '',
      explanationEn: json['e_en'] as String? ?? '',
      sourceLink: json['source'] as String? ?? '',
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

    final correctAr = correct.length == 1
        ? (correct.first['answer'] as String? ?? '').trim()
        : '';
    final wrongAr = wrong
        .map((answer) => (answer['answer'] as String? ?? '').trim())
        .where((answer) => answer.isNotEmpty)
        .toList(growable: false);

    final questionAr = (json['q'] as String? ?? '').trim();
    final questionEn = (json['q_en'] as String? ?? '').trim();
    final correctEn = (json['c_en'] as String? ?? '').trim();
    final rawWrongEn = json['w_en'];
    final wrongEn = rawWrongEn is List
        ? rawWrongEn.whereType<String>().map((value) => value.trim()).toList()
        : wrongAr;

    return Question(
      questionAr: questionAr,
      questionEn: questionEn,
      correctAr: correctAr,
      // The API currently documents Arabic-only questions. Fall back to the
      // Arabic text in English mode rather than showing empty answer buttons.
      correctEn: correctEn.isEmpty ? correctAr : correctEn,
      wrongAr: wrongAr,
      wrongEn: wrongEn.length == wrongAr.length ? wrongEn : wrongAr,
      explanationAr: (json['explanation'] as String? ?? '').trim(),
      explanationEn: (json['explanation_en'] as String? ?? '').trim(),
      sourceLink: (json['link'] as String? ?? '').trim(),
    );
  }

  static bool _isCorrect(dynamic value) {
    if (value is num) return value == 1;
    return value?.toString() == '1';
  }

  bool get isValidForQuiz =>
      questionAr.isNotEmpty &&
      correctAr.isNotEmpty &&
      wrongAr.length >= 2 &&
      wrongAr.every((answer) => answer.isNotEmpty);

  String questionText(bool isArabic) =>
      isArabic || questionEn.isEmpty ? questionAr : questionEn;
  String correctText(bool isArabic) =>
      isArabic || correctEn.isEmpty ? correctAr : correctEn;
  List<String> wrongTexts(bool isArabic) =>
      isArabic || wrongEn.isEmpty ? wrongAr : wrongEn;
  String explanationText(bool isArabic) =>
      isArabic || explanationEn.isEmpty ? explanationAr : explanationEn;
}
