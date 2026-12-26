import 'package:audioplayers/audioplayers.dart';
import '../../core/constants/app_constants.dart';
import 'storage_service.dart';

class AudioService {
  AudioService(this._storageService);

  final StorageService _storageService;
  final AudioPlayer _sfxPlayer = AudioPlayer();

  Future<void> playCorrect() => _playAsset(AppConstants.soundCorrect);

  Future<void> playWrong() => _playAsset(AppConstants.soundWrong);

  Future<void> playTimeout() => _playAsset(AppConstants.soundTimeout);

  Future<void> playStagePass() => _playAsset(AppConstants.soundStagePass);

  Future<void> playStageFail() => _playAsset(AppConstants.soundStageFail);

  Future<void> _playAsset(String assetPath) async {
    if (!_storageService.isSoundEnabled()) return;
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource(assetPath));
    } catch (_) {
      // Graceful fallback when MP3 assets are absent or audio hardware is unavailable.
    }
  }

  Future<void> dispose() async {
    await _sfxPlayer.dispose();
  }
}
