import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/localization/app_localizations.dart';
import 'core/localization/locale_controller.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/question_repository.dart';
import 'data/services/audio_service.dart';
import 'data/services/pool_rotation_service.dart';
import 'data/services/storage_service.dart';
import 'game/quiz_controller.dart';
import 'presentation/screens/splash_screen.dart';

class NoorAlIslamApp extends StatelessWidget {
  const NoorAlIslamApp({
    super.key,
    required this.storageService,
    required this.audioService,
    required this.questionRepository,
    required this.poolRotationService,
  });

  final StorageService storageService;
  final AudioService audioService;
  final QuestionRepository questionRepository;
  final PoolRotationService poolRotationService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<StorageService>.value(value: storageService),
        Provider<AudioService>.value(value: audioService),
        Provider<QuestionRepository>.value(value: questionRepository),
        Provider<PoolRotationService>.value(value: poolRotationService),
        ChangeNotifierProvider<LocaleController>(
          create: (_) => LocaleController(storageService)..init(),
        ),
        ChangeNotifierProvider<QuizController>(
          create: (_) => QuizController(
            storageService: storageService,
            audioService: audioService,
            questionRepository: questionRepository,
            poolRotationService: poolRotationService,
          )..loadProgress(),
        ),
      ],
      child: Consumer<LocaleController>(
        builder: (context, localeController, _) {
          return MaterialApp(
            onGenerateTitle: (ctx) => ctx.l10n.appName,
            debugShowCheckedModeBanner: false,
            locale: localeController.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.buildTheme(localeController.locale),
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
