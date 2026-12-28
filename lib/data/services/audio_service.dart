import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'storage_service.dart';

/// Sound effects are bundled locally. Approved narration clips are streamed
/// from Pollo's public CDN; if unavailable, Arabic female TTS is used when
/// the device exposes a voice explicitly marked as female.
class AudioService {
  AudioService(this._storageService, {AudioPlayer? player})
      : _fallbackPlayer = player;

  final StorageService _storageService;
  AudioPlayer? _fallbackPlayer;
  AudioPlayer? _voicePlayer;
  AudioPlayer get _narrationPlayer => _voicePlayer ??= AudioPlayer();
  final FlutterTts _tts = FlutterTts();
  final Map<String, AudioPool> _pools = <String, AudioPool>{};
  bool _initialized = false;
  bool _femaleArabicTtsAvailable = false;

  static const String _welcomeVoiceUrl =
      'https://videocdn.pollo.ai/web-cdn/pollo/production/cmy7954hu08gekz8r1mbt6y5v/audio/1798460833300-0eb69993-a8b5-427b-9c32-c932b9471cea.mp3';
  static const String _stagePassVoiceUrl =
      'https://videocdn.pollo.ai/web-cdn/pollo/production/cmy797y0m08z9767tiwenkze4/audio/1798460964184-876b4da5-81bb-46f9-b26c-7bbef5eb4df0.mp3';
  static const String _stageFailVoiceUrl =
      'https://videocdn.pollo.ai/web-cdn/pollo/production/cmy797zeb08uv1eqhw7ctjqsq/audio/1798460966264-0eef4ce2-ceeb-4557-a89e-c0fe66e797b3.mp3';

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
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);
      await _tts.awaitSpeakCompletion(true);
      final dynamic voices = await _tts.getVoices;
      if (voices is List) {
        for (final dynamic voice in voices) {
          if (voice is Map &&
              (voice['locale']?.toString().toLowerCase().startsWith('ar') ??
                  false) &&
              voice['gender']?.toString().toLowerCase() == 'female') {
            await _tts.setVoice(Map<String, String>.from(voice));
            _femaleArabicTtsAvailable = true;
            break;
          }
        }
      }
    } catch (_) {
      _femaleArabicTtsAvailable = false;
    }

    for (final String name in _soundNames) {
      try {
        _pools[name] = await AudioPool.createFromAsset(
          path: 'sounds/$name.mp3',
          maxPlayers: 2,
        );
      } catch (_) {}
    }
  }

  Future<void> playWelcome() => _playNarration(
        _welcomeVoiceUrl,
        'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ',
      );

  Future<void> playStagePassVoice() => _playNarration(
        _stagePassVoiceUrl,
        'هَذَا جَيِّدٌ، تَابِعُوا هَكَذَا',
      );

  Future<void> playStageFailVoice() => _playNarration(
        _stageFailVoiceUrl,
        'حَاوِلُوا مَرَّةً أُخْرَى، وَطَوِّرُوا مَعْلُومَاتِكُمْ',
      );

  Future<void> playAllStagesCompleteVoice() =>
      _speakWithFemaleVoice('أَتَمَّ اللَّهُ عَلَيْكُمْ عِلْمَهُ');

  Future<void> _playNarration(String url, String fallbackText) async {
    if (!_storageService.isSoundEnabled()) return;
    try {
      await _tts.stop();
      await _narrationPlayer.stop();
      await _narrationPlayer.play(UrlSource(url));
    } catch (_) {
      await _speakWithFemaleVoice(fallbackText);
    }
  }

  Future<void> _speakWithFemaleVoice(String text) async {
    if (!_storageService.isSoundEnabled() || !_femaleArabicTtsAvailable) return;
    try {
      await _narrationPlayer.stop();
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
    await _voicePlayer?.dispose();
    _voicePlayer = null;
    await _tts.stop();
  }
}
