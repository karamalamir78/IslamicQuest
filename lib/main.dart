import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app.dart';
import 'data/repositories/question_repository.dart';
import 'data/services/audio_service.dart';
import 'data/services/pool_rotation_service.dart';
import 'data/services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final StorageService storageService = StorageService(prefs);
  final AudioService audioService = AudioService(storageService);
  await audioService.initialize();
  final QuestionRepository questionRepository = QuestionRepository();
  final PoolRotationService poolRotationService = PoolRotationService(
    storageService,
  );

  runApp(
    NoorAlIslamApp(
      storageService: storageService,
      audioService: audioService,
      questionRepository: questionRepository,
      poolRotationService: poolRotationService,
    ),
  );
}
