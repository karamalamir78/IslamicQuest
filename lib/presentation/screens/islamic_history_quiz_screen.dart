import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../data/services/audio_service.dart';

class IslamicHistoryQuizScreen extends StatefulWidget {
  const IslamicHistoryQuizScreen({super.key});

  @override
  State<IslamicHistoryQuizScreen> createState() => _IslamicHistoryQuizScreenState();
}

class _IslamicHistoryQuizScreenState extends State<IslamicHistoryQuizScreen> {
  late final List<Map<String, dynamic>> _questions = _buildQuestions();
  int _index = 0;
  int _score = 0;
  int? _selected;
  bool _finished = false;

  List<Map<String, dynamic>> _buildQuestions() {
    final questions = <Map<String, dynamic>>[
      {'q':'متى وقعت غزوة بدر الكبرى؟','o':['1 هـ','2 هـ','3 هـ'],'a':1},
      {'q':'متى وقعت غزوة أحد؟','o':['2 هـ','3 هـ','5 هـ'],'a':1},
      {'q':'متى وقعت غزوة الخندق؟','o':['4 هـ','5 هـ','6 هـ'],'a':1},
      {'q':'في أي سنة كان صلح الحديبية؟','o':['6 هـ','7 هـ','8 هـ'],'a':0},
      {'q':'في أي سنة وقع فتح مكة؟','o':['6 هـ','7 هـ','8 هـ'],'a':2},
      {'q':'في أي سنة كانت غزوة تبوك؟','o':['8 هـ','9 هـ','10 هـ'],'a':1},
      {'q':'في أي سنة كانت حجة الوداع؟','o':['9 هـ','10 هـ','11 هـ'],'a':1},
      {'q':'في أي سنة توفي النبي محمد ﷺ؟','o':['10 هـ','11 هـ','12 هـ'],'a':1},
      {'q':'في أي سنة كانت الهجرة النبوية؟','o':['1 هـ','2 هـ','3 هـ'],'a':0},
      {'q':'في أي سنة توفي أبو بكر الصديق؟','o':['11 هـ','13 هـ','15 هـ'],'a':1},
      {'q':'في أي سنة استشهد عمر بن الخطاب؟','o':['21 هـ','23 هـ','25 هـ'],'a':1},
      {'q':'في أي سنة استشهد عثمان بن عفان؟','o':['33 هـ','35 هـ','37 هـ'],'a':1},
      {'q':'في أي سنة استشهد علي بن أبي طالب؟','o':['38 هـ','40 هـ','42 هـ'],'a':1},
      {'q':'في أي سنة وقعت معركة القادسية؟','o':['13 هـ','15 هـ','17 هـ'],'a':1},
      {'q':'في أي سنة وقعت معركة اليرموك؟','o':['13 هـ','15 هـ','18 هـ'],'a':1},
      {'q':'في أي سنة فُتح بيت المقدس في عهد عمر؟','o':['15 هـ','16 هـ','18 هـ'],'a':1},
      {'q':'في أي سنة وقعت معركة الجمل؟','o':['35 هـ','36 هـ','37 هـ'],'a':1},
      {'q':'في أي سنة وقعت معركة صفين؟','o':['36 هـ','37 هـ','38 هـ'],'a':1},
      {'q':'في أي سنة بويع أبو بكر بالخلافة؟','o':['10 هـ','11 هـ','13 هـ'],'a':1},
      {'q':'في أي سنة بدأ اعتماد التقويم الهجري في عهد عمر؟','o':['15 هـ','17 هـ','20 هـ'],'a':1},
    ];
    questions.shuffle(Random());
    return questions;
  }

  void _answer(int value) {
    if (_selected != null || _finished) return;
    final bool isCorrect = value == _questions[_index]['a'];
    setState(() {
      _selected = value;
      if (isCorrect) _score++;
    });
    final audio = context.read<AudioService>();
    unawaited(isCorrect ? audio.playCorrect() : audio.playWrong());
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (!mounted || _selected != value || _finished) return;
      _next();
    });
  }

  void _next() {
    setState(() {
      if (_index == _questions.length - 1) {
        _finished = true;
        unawaited(context.read<AudioService>().playStagePass());
      } else {
        _index++;
        _selected = null;
      }
    });
  }

  void _restart() {
    setState(() {
      _index = 0;
      _score = 0;
      _selected = null;
      _finished = false;
      _questions.shuffle(Random());
    });
  }

  @override
  Widget build(BuildContext context) {
    final q = _questions[_index];
    final options = q['o'] as List<String>;
    final answer = q['a'] as int;
    return Scaffold(
      appBar: AppBar(title: const Text('تاريخ الإسلام')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: _finished
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.emoji_events_rounded, size: 72, color: AppColors.gold),
                  const SizedBox(height: 16),
                  const Text('انتهت المسابقة', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Text('نتيجتك: $_score من ${_questions.length}', style: const TextStyle(fontSize: 20)),
                  const SizedBox(height: 20),
                  ElevatedButton(onPressed: _restart, child: const Text('إعادة المسابقة')),
                ]))
              : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('السؤال ${_index + 1} من ${_questions.length}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text('النقاط: $_score', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ]),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(value: (_index + 1) / _questions.length, color: AppColors.deepGreen),
                  const SizedBox(height: 18),
                  Expanded(child: Card(child: Center(child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(q['q'] as String, textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppColors.deepGreen, fontWeight: FontWeight.w800)),
                  )))),
                  const SizedBox(height: 14),
                  for (var i = 0; i < options.length; i++) ...[
                    ElevatedButton(
                      onPressed: _selected == null ? () => _answer(i) : null,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        backgroundColor: _selected == i
                            ? (i == answer ? AppColors.correctGreen : AppColors.wrongRed)
                            : null,
                      ),
                      child: Text(options[i], style: const TextStyle(fontSize: 18)),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (_selected != null) ...[
                    Text(_selected == answer ? 'إجابة صحيحة' : 'الإجابة الصحيحة: ${options[answer]}',
                      textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ElevatedButton(onPressed: _next,
                      child: Text(_index == _questions.length - 1 ? 'عرض النتيجة' : 'السؤال التالي')),
                  ],
                ]),
        ),
      ),
    );
  }
}
