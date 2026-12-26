import 'question.dart';

class QuestionPool {
  const QuestionPool({
    required this.categoryId,
    required this.poolIndex,
    required this.assetFile,
    required this.questions,
  });

  final String categoryId;
  final int poolIndex;
  final String assetFile;
  final List<Question> questions;
}
