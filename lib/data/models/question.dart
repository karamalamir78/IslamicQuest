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

  factory Question.fromApiJson(Map<String, dynamic> json) {
    final answers = (json['answers'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList(growable: false);
    final correct = answers.where((answer) => answer['t'] == 1).toList();
    final wrong = answers.where((answer) => answer['t'] != 1).toList();
    return Question(
      questionAr: (json['q'] as String? ?? '').trim(),
      questionEn: (json['q_en'] as String? ?? '').trim(),
      correctAr: correct.isEmpty
          ? ''
          : (correct.first['answer'] as String? ?? '').trim(),
      correctEn: correct.isEmpty
          ? ''
          : (correct.first['answer'] as String? ?? '').trim(),
      wrongAr: wrong
          .map((answer) => (answer['answer'] as String? ?? '').trim())
          .toList(),
      wrongEn: wrong
          .map((answer) => (answer['answer'] as String? ?? '').trim())
          .toList(),
      explanationAr: '',
      explanationEn: '',
      sourceLink: (json['link'] as String? ?? '').trim(),
    );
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
