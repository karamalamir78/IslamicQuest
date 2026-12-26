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
  });

  final String questionAr;
  final String questionEn;
  final String correctAr;
  final String correctEn;
  final List<String> wrongAr;
  final List<String> wrongEn;
  final String explanationAr;
  final String explanationEn;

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
    );
  }

  String questionText(bool isArabic) => isArabic ? questionAr : questionEn;
  String correctText(bool isArabic) => isArabic ? correctAr : correctEn;
  List<String> wrongTexts(bool isArabic) => isArabic ? wrongAr : wrongEn;
  String explanationText(bool isArabic) =>
      isArabic ? explanationAr : explanationEn;
}
