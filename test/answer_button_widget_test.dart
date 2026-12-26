import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noorquest/presentation/widgets/answer_button.dart';

void main() {
  testWidgets('AnswerButton invokes onTap when enabled', (tester) async {
    bool tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AnswerButton(
            label: 'Al-Baqarah',
            enabled: true,
            showResult: false,
            isSelected: false,
            isCorrect: false,
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Al-Baqarah'));
    await tester.pump();
    expect(tapped, isTrue);
  });
}
