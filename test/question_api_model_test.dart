import 'package:flutter_test/flutter_test.dart';
import 'package:noorquest/data/models/question.dart';
import 'package:noorquest/data/repositories/question_repository.dart';

void main() {
  test('repository rejects unknown categories instead of loading Quran by mistake', () async {
    final repository = QuestionRepository();
    addTearDown(repository.dispose);

    await expectLater(
      repository.loadPool(categoryId: 'unknown-category', poolIndex: 0),
      throwsArgumentError,
    );
  });

  group('Question.fromApiJson', () {
    test('maps the documented IslamicQuizAPI response and source link', () {
      final question = Question.fromApiJson({
        'id': 1,
        'q': 'من أسماء سورة الفاتحة؟',
        'link': 'https://dorar.net/tafseer/1#tt1',
        'answers': [
          {'answer': 'فاتحة الكتاب', 't': 1},
          {'answer': 'أم السور', 't': 0},
          {'answer': 'نور الهداية', 't': 0},
        ],
        'category': 'التفسير',
        'topic': 'الفاتحة',
      });

      expect(question.questionAr, 'من أسماء سورة الفاتحة؟');
      expect(question.correctAr, 'فاتحة الكتاب');
      expect(question.wrongAr, ['أم السور', 'نور الهداية']);
      expect(question.sourceLink, 'https://dorar.net/tafseer/1#tt1');
      expect(question.isValidForQuiz, isTrue);
    });

    test('rejects ambiguous records with more than one correct answer', () {
      final question = Question.fromApiJson({
        'q': 'سؤال',
        'answers': [
          {'answer': 'صحيح 1', 't': 1},
          {'answer': 'صحيح 2', 't': 1},
          {'answer': 'خطأ', 't': 0},
          {'answer': 'خطأ آخر', 't': 0},
        ],
      });

      expect(question.correctAr, isEmpty);
      expect(question.isValidForQuiz, isFalse);
    });

    test('rejects duplicate answer choices', () {
      final question = Question.fromApiJson({
        'q': 'سؤال مكرر',
        'answers': [
          {'answer': 'الإجابة', 't': 1},
          {'answer': 'الإجابة', 't': 0},
          {'answer': 'خيار آخر', 't': 0},
        ],
      });

      expect(question.isValidForQuiz, isFalse);
    });

    test('handles malformed local JSON fields without unsafe casts', () {
      final question = Question.fromJson({
        'q': 42,
        'c': null,
        'w': 'not-a-list',
        'w_en': [1, 'Wrong'],
      });

      expect(question.questionAr, isEmpty);
      expect(question.correctAr, isEmpty);
      expect(question.wrongAr, isEmpty);
      expect(question.wrongEn, ['Wrong']);
      expect(question.isValidForQuiz, isFalse);
    });

    test('does not produce empty answer labels when English is unavailable', () {
      final question = Question.fromApiJson({
        'q': 'سؤال عربي',
        'answers': [
          {'answer': 'الإجابة', 't': 1},
          {'answer': 'خطأ أول', 't': 0},
          {'answer': 'خطأ ثان', 't': 0},
        ],
      });

      expect(question.correctText(false), 'الإجابة');
      expect(question.wrongTexts(false), ['خطأ أول', 'خطأ ثان']);
    });
  });
}
