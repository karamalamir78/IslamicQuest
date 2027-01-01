import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/game_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/localization/locale_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../game/quiz_controller.dart';
import '../../data/services/audio_service.dart';
import 'settings_screen.dart';
import 'stage_intro_screen.dart';
import 'stages_archive_screen.dart';
import 'yes_no_quiz_screen.dart';
import 'islamic_history_quiz_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AudioService>().playWelcome();
    });
  }

  void _open(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleController>();
    final quiz = context.watch<QuizController>();
    final l10n = context.l10n;
    final progress = quiz.progress;
    final tiles = <_HomeTile>[
      _HomeTile(
        title: progress.totalScore > 0 || progress.currentStage > 1
            ? l10n.continueGame : l10n.startGame,
        subtitle: locale.isArabic ? 'تابع مسابقة المراحل' : 'Continue the stage quiz',
        icon: Icons.play_circle_fill_rounded,
        onTap: () => _open(const StageIntroScreen()),
        primary: true,
      ),
      _HomeTile(
        title: locale.isArabic ? 'مراحل وأسئلة سابقة' : 'Stages & past questions',
        subtitle: locale.isArabic ? 'استعرض المراحل وبنك الأسئلة' : 'Browse stages and question bank',
        icon: Icons.history_edu_rounded,
        onTap: () => _open(const StagesArchiveScreen()),
      ),
      _HomeTile(
        title: locale.isArabic ? 'نعم أو لا' : 'Yes or No',
        subtitle: locale.isArabic ? 'اختبر معلوماتك بـ 300 سؤال' : 'Test yourself with 300 questions',
        icon: Icons.rule_rounded,
        onTap: () => _open(const YesNoQuizScreen()),
      ),
      _HomeTile(
        title: locale.isArabic ? 'تاريخ الإسلام' : 'Islamic History',
        subtitle: locale.isArabic ? 'اختبر معلوماتك في السيرة والتاريخ الإسلامي' : 'Explore the Seerah and Islamic history',
        icon: Icons.account_balance_rounded,
        onTap: () => _open(const IslamicHistoryQuizScreen()),
      ),
      _HomeTile(
        title: l10n.settings,
        subtitle: locale.isArabic ? 'اللغة والصوت والإعدادات' : 'Language, sound and preferences',
        icon: Icons.settings_rounded,
        onTap: () => _open(const SettingsScreen()),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appName),
        actions: [
          TextButton.icon(
            onPressed: locale.toggleLocale,
            icon: const Icon(Icons.language, color: AppColors.gold),
            label: Text(locale.isArabic ? l10n.english : l10n.arabic,
              style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(builder: (context, constraints) {
          final compact = constraints.maxHeight < 620;
          return SingleChildScrollView(
            padding: EdgeInsets.all(compact ? 14 : 20),
            child: Column(
              children: [
                const SizedBox(height: 4),
                Container(
                  width: compact ? 76 : 92,
                  height: compact ? 76 : 92,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.white, shape: BoxShape.circle,
                    border: Border.all(color: AppColors.gold, width: 2.5),
                  ),
                  child: Image.asset(AppConstants.logoAssetPath, fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(Icons.auto_stories,
                      size: 48, color: AppColors.deepGreen)),
                ),
                const SizedBox(height: 10),
                Text(l10n.appName, textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.deepGreen, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(l10n.totalProgressLabel(progress.currentStage,
                        GameConstants.totalStages, progress.totalScore),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      ClipRRect(borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: (progress.currentStage / GameConstants.totalStages).clamp(0.0, 1.0),
                          minHeight: 8, backgroundColor: AppColors.cream,
                          color: AppColors.deepGreen)),
                    ]),
                  ),
                ),
                const SizedBox(height: 14),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: tiles.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12,
                    childAspectRatio: 1.18,
                  ),
                  itemBuilder: (context, index) {
                    final tile = tiles[index];
                    return _HomeTileCard(tile: tile);
                  },
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => launchUrl(Uri.parse('https://www.buymeacoffee.com/'),
                    mode: LaunchMode.externalApplication),
                  icon: const Icon(Icons.coffee),
                  label: Text(locale.isArabic ? 'اشتري لي قهوة' : 'Buy me a coffee'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.deepGreen,
                    side: const BorderSide(color: AppColors.gold),
                    minimumSize: const Size.fromHeight(46)),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _HomeTile {
  const _HomeTile({required this.title, required this.subtitle, required this.icon,
    required this.onTap, this.primary = false});
  final String title, subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;
}

class _HomeTileCard extends StatelessWidget {
  const _HomeTileCard({required this.tile});
  final _HomeTile tile;
  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: tile.onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: tile.primary ? const LinearGradient(
            colors: [AppColors.deepGreen, AppColors.darkGreen]) : null),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(tile.icon, size: 32,
              color: tile.primary ? AppColors.white : AppColors.deepGreen),
            const SizedBox(height: 8),
            Text(tile.title, textAlign: TextAlign.center, maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: tile.primary ? AppColors.white : AppColors.deepGreen)),
            const SizedBox(height: 4),
            Text(tile.subtitle, textAlign: TextAlign.center, maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: tile.primary ? AppColors.white : AppColors.mutedInk)),
          ],
        ),
      ),
    ),
  );
}
