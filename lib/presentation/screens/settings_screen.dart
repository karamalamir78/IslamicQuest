import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/localization/locale_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../data/services/storage_service.dart';
import '../../game/quiz_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _soundEnabled;
  late bool _musicEnabled;
  static const String _email = 'pointtech91@gmail.com';
  static const String _storeUrl = 'https://play.google.com/store/apps/details?id=com.noorquest.app';
  static const String _coffeeUrl = 'https://www.buymeacoffee.com/';

  @override
  void initState() {
    super.initState();
    final storage = context.read<StorageService>();
    _soundEnabled = storage.isSoundEnabled();
    _musicEnabled = storage.isMusicEnabled();
  }

  Future<void> _open(Uri uri) async {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.actionUnavailable)),
      );
    }
  }

  void _showAbout() {
    final l10n = context.l10n;
    showAboutDialog(
      context: context,
      applicationName: l10n.appName,
      applicationVersion: '1.0.1',
      applicationIcon: const Icon(Icons.auto_stories, color: AppColors.deepGreen, size: 42),
      children: [
        Text(l10n.allRightsReserved),
        const SizedBox(height: 8),
        Text(l10n.developerCredit),
        const SizedBox(height: 8),
        const SelectableText(_email),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final localeController = context.watch<LocaleController>();
    final storage = context.read<StorageService>();
    final quizController = context.read<QuizController>();
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.language, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    SegmentedButton<String>(
                      segments: [
                        ButtonSegment(value: AppConstants.arabicLocaleCode, label: Text(l10n.arabic)),
                        ButtonSegment(value: AppConstants.englishLocaleCode, label: Text(l10n.english)),
                      ],
                      selected: <String>{localeController.locale.languageCode},
                      onSelectionChanged: (selection) => localeController.setLocale(selection.first),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    activeColor: AppColors.deepGreen,
                    title: Text(l10n.soundEffects),
                    value: _soundEnabled,
                    onChanged: (value) async {
                      setState(() => _soundEnabled = value);
                      await storage.setSoundEnabled(value);
                    },
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    activeColor: AppColors.deepGreen,
                    title: Text(l10n.backgroundMusic),
                    value: _musicEnabled,
                    onChanged: (value) async {
                      setState(() => _musicEnabled = value);
                      await storage.setMusicEnabled(value);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.share, color: AppColors.deepGreen),
                    title: Text(l10n.shareApp),
                    onTap: () => Share.share('${l10n.appName}\n${l10n.shareAppMessage}\n$_storeUrl'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.mail_outline, color: AppColors.deepGreen),
                    title: Text(l10n.contactUs),
                    subtitle: const Text(_email),
                    onTap: () => _open(Uri(scheme: 'mailto', path: _email, queryParameters: {'subject': l10n.appName})),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.info_outline, color: AppColors.deepGreen),
                    title: Text(l10n.aboutApp),
                    onTap: _showAbout,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.star_rate, color: AppColors.gold),
                    title: Text(l10n.rateApp),
                    onTap: () => _open(Uri.parse(_storeUrl)),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.coffee, color: AppColors.gold),
                    title: Text(l10n.buyMeCoffee),
                    onTap: () => _open(Uri.parse(_coffeeUrl)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.wrongRed,
                side: const BorderSide(color: AppColors.wrongRed),
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(l10n.resetProgress),
                    content: Text(l10n.resetProgressConfirm),
                    actions: [
                      TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l10n.cancel)),
                      FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(l10n.confirm)),
                    ],
                  ),
                );
                if (confirmed == true) await quizController.resetAllProgress();
              },
              icon: const Icon(Icons.restart_alt),
              label: Text(l10n.resetProgress),
            ),
          ],
        ),
      ),
    );
  }
}
