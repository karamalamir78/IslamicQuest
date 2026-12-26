import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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

  @override
  void initState() {
    super.initState();
    final StorageService storage = context.read<StorageService>();
    _soundEnabled = storage.isSoundEnabled();
    _musicEnabled = storage.isMusicEnabled();
  }

  @override
  Widget build(BuildContext context) {
    final LocaleController localeController = context.watch<LocaleController>();
    final StorageService storage = context.read<StorageService>();
    final QuizController quizController = context.read<QuizController>();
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
                    Text(
                      l10n.language,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<String>(
                      segments: [
                        ButtonSegment<String>(
                          value: AppConstants.arabicLocaleCode,
                          label: Text(l10n.arabic),
                        ),
                        ButtonSegment<String>(
                          value: AppConstants.englishLocaleCode,
                          label: Text(l10n.english),
                        ),
                      ],
                      selected: <String>{localeController.locale.languageCode},
                      onSelectionChanged: (selection) {
                        localeController.setLocale(selection.first);
                      },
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
                    activeThumbColor: AppColors.deepGreen,
                    title: Text(l10n.soundEffects),
                    value: _soundEnabled,
                    onChanged: (value) async {
                      setState(() => _soundEnabled = value);
                      await storage.setSoundEnabled(value);
                    },
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    activeThumbColor: AppColors.deepGreen,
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
            const SizedBox(height: 20),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.wrongRed,
                side: const BorderSide(color: AppColors.wrongRed),
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: () async {
                final bool? confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(l10n.resetProgress),
                    content: Text(l10n.resetProgressConfirm),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: Text(l10n.cancel),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        child: Text(l10n.confirm),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  await quizController.resetAllProgress();
                }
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
