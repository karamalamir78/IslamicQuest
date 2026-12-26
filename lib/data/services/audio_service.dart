import 'package:audioplayers/audioplayers.dart';
import '../../core/constants/app_constants.dart';
import 'storage_service.dart';

class AudioService {
  AudioService(this._storageService, {AudioPlayer? player})
      : _sfxPlayer = player;

  final StorageService _storageService;
  // Create the platform player lazily so services can be safely instantiated
  // in unit tests and in environments without an audio plugin implementation.
  AudioPlayer? _sfxPlayer;

  Future<void> playCorrect() => _playAsset(AppConstants.soundCorrect);

  Future<void> playWrong() => _playAsset(AppConstants.soundWrong);

  Future<void> playTimeout() => _playAsset(AppConstants.soundTimeout);

  Future<void> playStagePass() => _playAsset(AppConstants.soundStagePass);

  Future<void> playStageFail() => _playAsset(AppConstants.soundStageFail);

  Future<void> _playAsset(String assetPath) async {
    if (!_storageService.isSoundEnabled()) return;
    try {
      final AudioPlayer player = _sfxPlayer ??= AudioPlayer();
      await player.stop();
      await player.play(AssetSource(assetPath));
    } catch (_) {
      // Graceful fallback when MP3 assets are absent or audio hardware is unavailable.
    }
  }

  Future<void> dispose() async {
    await _sfxPlayer?.dispose();
    _sfxPlayer = null;
  }
}
