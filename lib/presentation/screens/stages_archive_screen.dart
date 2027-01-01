import 'dart:convert';
import 'package:flutter/material.dart';
import '../../core/constants/game_constants.dart';
import '../../core/theme/app_colors.dart';
import 'stage_intro_screen.dart';

class StagesArchiveScreen extends StatelessWidget {
  const StagesArchiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final questionsFuture = DefaultAssetBundle.of(context)
        .loadString('assets/questions/general_knowledge_all.json')
        .then((raw) => (jsonDecode(raw) as List).whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e)).toList());
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('المراحل والأسئلة السابقة'),
          bottom: const TabBar(tabs: [
            Tab(icon: Icon(Icons.grid_view_rounded), text: 'المراحل'),
            Tab(icon: Icon(Icons.history_edu), text: 'الأسئلة السابقة'),
          ]),
        ),
        body: TabBarView(children: [
          GridView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: GameConstants.totalStages,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10,
              childAspectRatio: 1.12,
            ),
            itemBuilder: (context, index) {
              final number = index + 1;
              return Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => StageIntroScreen(stageNumber: number))),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    CircleAvatar(backgroundColor: AppColors.deepGreen,
                      child: Text('$number', style: const TextStyle(
                        color: AppColors.white, fontWeight: FontWeight.bold))),
                    const SizedBox(height: 8),
                    const Text('المرحلة', style: TextStyle(fontWeight: FontWeight.w700)),
                  ]),
                ),
              );
            },
          ),
          FutureBuilder<List<Map<String, dynamic>>>(
            future: questionsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError || !snapshot.hasData) {
                return const Center(child: Text('تعذر تحميل الأسئلة السابقة'));
              }
              final questions = snapshot.data!;
              return ListView.separated(
                padding: const EdgeInsets.all(14),
                itemCount: questions.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final q = questions[index];
                  return Card(child: ListTile(
                    leading: CircleAvatar(backgroundColor: AppColors.cream,
                      child: Text('${index + 1}', style: const TextStyle(color: AppColors.deepGreen))),
                    title: Text((q['q'] ?? '').toString(), textDirection: TextDirection.rtl),
                    subtitle: Text('الإجابة: ${q['c'] ?? ''}', textDirection: TextDirection.rtl,
                      style: const TextStyle(color: AppColors.deepGreen, fontWeight: FontWeight.w700)),
                  ));
                },
              );
            },
          ),
        ]),
      ),
    );
  }
}
