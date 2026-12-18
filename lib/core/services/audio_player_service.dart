import 'package:just_audio/just_audio.dart';

class AudioPlayerService {
  static final AudioPlayerService _instance = AudioPlayerService._internal();
  factory AudioPlayerService() => _instance;
  AudioPlayerService._internal();

  final AudioPlayer player = AudioPlayer();
  String? currentId;

  Stream<PlayerState> get playerStateStream => player.playerStateStream;
  Stream<Duration> get positionStream => player.positionStream;
  Stream<Duration?> get durationStream => player.durationStream;

  Future<void> playUrl(String id, String url) async {
    if (currentId == id && player.playing) {
      await pause();
      return;
    }
    if (currentId != id) {
      currentId = id;
      await player.setUrl(url);
    }
    await player.play();
  }

  Future<void> pause() => player.pause();
  Future<void> stop() async {
    await player.stop();
    currentId = null;
  }

  Future<void> seek(Duration d) => player.seek(d);

  void dispose() {
    player.dispose();
  }
}
