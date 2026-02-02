// audio_player_manager.dart
import 'package:just_audio/just_audio.dart';

class AudioPlayerManager {
  static final AudioPlayerManager _instance = AudioPlayerManager._internal();
  factory AudioPlayerManager() => _instance;

  late final AudioPlayer player;

  AudioPlayerManager._internal() {
    player = AudioPlayer();
  }
  
}
