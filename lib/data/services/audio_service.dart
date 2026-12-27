import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'storage_service.dart';

/// Local sound effects and on-device spoken prompts. No remote audio hosts.
class AudioService {
  AudioService(this._storageService, {AudioPlayer? player})
      : _fallbackPlayer = player;

  final StorageService _storageService;
  AudioPlayer? _fallbackPlayer;
  final FlutterTts _tts = FlutterTts();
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

  Future<void> playWelcome() =>
      _playVoice('السلام عليكم، أهلاً بكم في مسابقة اختبر نفسك.');

  Future<void> playStagePassVoice() => _playVoice('واصلوا هكذا، أحسنتم!');

  Future<void> playStageFailVoice() =>
      _playVoice('طوّروا معلوماتكم، وحاولوا من جديد.');

  Future<void> _playVoice(String text) async {
    if (!_storageService.isSoundEnabled()) return;
    try {
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {}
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
    } catch (_) {}
  }

  Future<void> dispose() async {
    for (final AudioPool pool in _pools.values) {
      try {
        await pool.dispose();
      } catch (_) {}
    }
    _pools.clear();
    await _fallbackPlayer?.dispose();
    _fallbackPlayer = null;
    await _tts.stop();
  }
}
