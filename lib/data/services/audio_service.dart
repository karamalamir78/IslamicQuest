import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'storage_service.dart';

/// Offline effects plus generated spoken prompts (streamed when connected,
/// with the device's Arabic speech engine as an offline fallback).
class AudioService {
  AudioService(this._storageService, {AudioPlayer? player})
      : _fallbackPlayer = player;

  final StorageService _storageService;
  AudioPlayer? _fallbackPlayer;
  AudioPlayer? _voicePlayer;
  AudioPlayer? _heartbeatPlayer;

  AudioPlayer get _voice => _voicePlayer ??= AudioPlayer();
  AudioPlayer get _heartbeat => _heartbeatPlayer ??= AudioPlayer();
  final FlutterTts _tts = FlutterTts();
  final Map<String, AudioPool> _pools = <String, AudioPool>{};
  bool _initialized = false;
  bool _heartbeatStarted = false;

  static const String _welcomeUrl =
      'https://www.aidocmaker.com/g0/audio?name=f99cc55afd064ac08bcb637e88f6d54c';
  static const String _passUrl =
      'https://www.aidocmaker.com/g0/audio?name=183970706afc461894035cc3c96efa51';
  static const String _failUrl =
      'https://www.aidocmaker.com/g0/audio?name=61efcb986ee1465a801adcab95694c0f';

  static const List<String> _soundNames = <String>[
    'tap',
    'select',
    'success',
    'error',
    'timer_end',
    'goal_reached',
    'warning',
  ];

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
    } catch (_) {}

    try {
      await _tts.setLanguage('ar-SA');
      await _tts.setSpeechRate(0.43);
      await _tts.setPitch(0.78);
      await _tts.setVolume(1.0);
      await _tts.awaitSpeakCompletion(true);
      final dynamic voices = await _tts.getVoices;
      if (voices is List) {
        for (final dynamic voice in voices) {
          if (voice is Map &&
              (voice['locale']?.toString().toLowerCase().startsWith('ar') ??
                  false) &&
              voice['gender']?.toString().toLowerCase() == 'male') {
            await _tts.setVoice(Map<String, String>.from(voice));
            break;
          }
        }
      }
    } catch (_) {}

    for (final String name in _soundNames) {
      try {
        _pools[name] = await AudioPool.createFromAsset(
          path: 'sounds/$name.mp3',
          maxPlayers: 2,
        );
      } catch (_) {}
    }
  }

  Future<void> playWelcome() => _playVoice(
        _welcomeUrl,
        'السلام عليكم، أهلاً بكم في مسابقة اختبر نفسك.',
      );

  Future<void> playStagePassVoice() => _playVoice(
        _passUrl,
        'واصلوا هكذا، أحسنتم!',
      );

  Future<void> playStageFailVoice() => _playVoice(
        _failUrl,
        'طوّروا معلوماتكم، وحاولوا من جديد.',
      );

  Future<void> _playVoice(String url, String fallbackText) async {
    if (!_storageService.isSoundEnabled()) return;
    try {
      await _voice.stop();
      await _voice.play(UrlSource(url));
    } catch (_) {
      try {
        await _tts.stop();
        await _tts.speak(fallbackText);
      } catch (_) {}
    }
  }

  Future<void> playTap() => _playSound('tap');
  Future<void> playSelect() => _playSound('select');
  Future<void> playCorrect() => _playSound('success');
  Future<void> playWrong() => _playSound('error');
  Future<void> playTimeout() => _playSound('timer_end');
  Future<void> playStagePass() => _playSound('goal_reached');
  Future<void> playStageFail() => _playSound('warning');

  Future<void> startHeartbeat() async {
    if (!_storageService.isSoundEnabled() || _heartbeatStarted) return;
    try {
      await _heartbeat.stop();
      await _heartbeat.setReleaseMode(ReleaseMode.loop);
      await _heartbeat.setVolume(0.18);
      await _heartbeat.play(AssetSource('sounds/heartbeat.wav'));
      _heartbeatStarted = true;
    } catch (_) {
      _heartbeatStarted = false;
    }
  }

  Future<void> setHeartbeatIntensity(int secondsRemaining) async {
    if (!_heartbeatStarted || !_storageService.isSoundEnabled()) return;
    final double elapsed = ((20 - secondsRemaining).clamp(0, 20)) / 20;
    final double volume = 0.18 + (0.72 * elapsed * elapsed);
    try {
      await _heartbeat.setVolume(volume.clamp(0.18, 0.9));
    } catch (_) {}
  }

  Future<void> stopHeartbeat() async {
    if (!_heartbeatStarted) return;
    _heartbeatStarted = false;
    try {
      await _heartbeat.stop();
    } catch (_) {}
  }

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
    } catch (_) {}
  }

  Future<void> dispose() async {
    await stopHeartbeat();
    for (final AudioPool pool in _pools.values) {
      try {
        await pool.dispose();
      } catch (_) {}
    }
    _pools.clear();
    await _fallbackPlayer?.dispose();
    _fallbackPlayer = null;
    await _voicePlayer?.dispose();
    _voicePlayer = null;
    await _heartbeatPlayer?.dispose();
    _heartbeatPlayer = null;
    await _tts.stop();
  }
}
