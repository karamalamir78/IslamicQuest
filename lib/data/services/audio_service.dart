import 'package:audioplayers/audioplayers.dart';
import 'storage_service.dart';

/// Bundled, offline-first sound effects from the Halal Sound Effects collection.
class AudioService {
  AudioService(this._storageService, {AudioPlayer? player})
      : _fallbackPlayer = player;

  final StorageService _storageService;
  AudioPlayer? _fallbackPlayer;
  final Map<String, AudioPool> _pools = <String, AudioPool>{};
  bool _initialized = false;

  static const List<String> _soundNames = <String>[
    'tap',
    'select',
    'success',
    'error',
    'timer_end',
    'goal_reached',
    'warning',
  ];

  /// Preloads bundled sounds for immediate playback without internet access.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    try {
      await AudioPlayer.global.setAudioContext(
        AudioContextConfig(
          respectSilence: true,
          focus: AudioContextConfigFocus.mixWithOthers,
        ).build(),
      );
    } catch (_) {
      // Continue with platform defaults if the audio context is unavailable.
    }

    for (final String name in _soundNames) {
      try {
        _pools[name] = await AudioPool.createFromAsset(
          path: 'sounds/$name.mp3',
          maxPlayers: 2,
        );
      } catch (_) {
        // The fallback player below handles unavailable pools gracefully.
      }
    }
  }

  Future<void> playTap() => _playSound('tap');
  Future<void> playSelect() => _playSound('select');
  Future<void> playCorrect() => _playSound('success');
  Future<void> playWrong() => _playSound('error');
  Future<void> playTimeout() => _playSound('timer_end');
  Future<void> playStagePass() => _playSound('goal_reached');
  Future<void> playStageFail() => _playSound('warning');

  Future<void> _playSound(String name) async {
    if (!_storageService.isSoundEnabled()) return;

    try {
      final AudioPool? pool = _pools[name];
      if (pool != null) {
        await pool.start(volume: 0.6);
        return;
      }

      final AudioPlayer player = _fallbackPlayer ??= AudioPlayer();
      await player.stop();
      await player.setVolume(0.6);
      await player.play(AssetSource('sounds/$name.mp3'));
    } catch (_) {
      // Audio is optional: gameplay must remain usable if playback fails.
    }
  }

  Future<void> dispose() async {
    for (final AudioPool pool in _pools.values) {
      try {
        await pool.dispose();
      } catch (_) {
        // Ignore platform disposal errors.
      }
    }
    _pools.clear();
    await _fallbackPlayer?.dispose();
    _fallbackPlayer = null;
  }
}
