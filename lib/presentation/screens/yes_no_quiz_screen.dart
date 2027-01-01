import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../data/services/audio_service.dart';

class YesNoQuizScreen extends StatefulWidget {
  const YesNoQuizScreen({super.key});
  @override
  State<YesNoQuizScreen> createState() => _YesNoQuizScreenState();
}

class _YesNoQuizScreenState extends State<YesNoQuizScreen> {
  late Future<List<Map<String, dynamic>>> _load;
  List<Map<String, dynamic>> _questions = [];
  int _index = 0, _score = 0;
  String? _chosen;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _load = _readQuestions();
  }

  Future<List<Map<String, dynamic>>> _readQuestions() async {
    final encoded = await rootBundle.loadString('assets/questions/islamic_true_false_300.json.gz.b64');
    final decoded = utf8.decode(gzip.decode(base64.decode(encoded.trim())));
    final list = (jsonDecode(decoded) as List).whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e)).toList();
    list.shuffle(Random());
    return list;
  }

  void _answer(String value) {
    if (_chosen != null || _finished) return;
    final bool isCorrect = value == _questions[_index]['answer'];
    setState(() {
      _chosen = value;
      if (isCorrect) _score++;
    });
    final audio = context.read<AudioService>();
    unawaited(isCorrect ? audio.playCorrect() : audio.playWrong());
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (!mounted || _chosen != value || _finished) return;
      _next();
    });
  }

  void _next() {
    setState(() {
      if (_index + 1 >= _questions.length) {
        _finished = true;
        unawaited(context.read<AudioService>().playStagePass());
      } else {
        _index++;
        _chosen = null;
      }
    });
  }

  void _restart() {
    setState(() {
      _index = 0; _score = 0; _chosen = null; _finished = false;
      _load = _readQuestions();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مسابقة نعم أم لا')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _load,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('تعذر تحميل بنك الأسئلة'));
          }
          _questions = snapshot.data!;
          if (_finished) {
            return Center(child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.emoji_events_rounded, size: 72, color: AppColors.gold),
                const SizedBox(height: 16),
                const Text('أحسنت! انتهت المسابقة', style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.deepGreen)),
                const SizedBox(height: 12),
                Text('نتيجتك: $_score من ${_questions.length}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                SizedBox(width: double.infinity, child: ElevatedButton(
                  onPressed: _restart, child: const Text('إعادة المسابقة'))),
              ]),
            ));
          }
          final q = _questions[_index];
          final correct = q['answer'].toString();
          return SafeArea(child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('السؤال ${_index + 1} من ${_questions.length}',
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.deepGreen)),
                Text('النقاط: $_score', style: const TextStyle(fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 10),
              LinearProgressIndicator(value: (_index + 1) / _questions.length,
                color: AppColors.deepGreen, backgroundColor: AppColors.cream),
              const SizedBox(height: 20),
              Expanded(child: Card(
                child: Padding(padding: const EdgeInsets.all(22),
                  child: Center(child: Text(q['question'].toString(),
                    textAlign: TextAlign.center, textDirection: TextDirection.rtl,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800, color: AppColors.deepGreen))),
                ),
              )),
              if (_chosen != null) ...[
                const SizedBox(height: 12),
                Text(_chosen == correct ? 'إجابة صحيحة' : 'الإجابة الصحيحة: $correct',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18,
                    color: _chosen == correct ? AppColors.correctGreen : AppColors.wrongRed)),
              ],
              const SizedBox(height: 14),
              Row(children: [
                Expanded(child: ElevatedButton(
                  onPressed: _chosen == null ? () => _answer('نعم') : null,
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.correctGreen,
                    minimumSize: const Size.fromHeight(56)),
                  child: const Text('نعم', style: TextStyle(fontSize: 20)))),
                const SizedBox(width: 12),
                Expanded(child: ElevatedButton(
                  onPressed: _chosen == null ? () => _answer('لا') : null,
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.wrongRed,
                    minimumSize: const Size.fromHeight(56)),
                  child: const Text('لا', style: TextStyle(fontSize: 20)))),
              ]),
              if (_chosen != null) ...[
                const SizedBox(height: 10),
                ElevatedButton(onPressed: _next,
                  child: Text(_index + 1 == _questions.length ? 'عرض النتيجة' : 'السؤال التالي')),
              ],
            ]),
          ));
        },
      ),
    );
  }
}
