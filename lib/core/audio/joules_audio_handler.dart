import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart' as ja;
import '../../domain/entities/track.dart';

class JoulesAudioHandler extends BaseAudioHandler with SeekHandler {
  final _player = ja.AudioPlayer();

  // Wired by PlayerNotifier
  void Function()? onSkipNext;
  void Function()? onSkipPrevious;
  void Function()? onCompleted;

  // Streams forwarded to PlayerNotifier
  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;
  Stream<ja.PlayerState> get playerStateStream => _player.playerStateStream;
  bool get isPlaying => _player.playing;

  JoulesAudioHandler() {
    _player.playbackEventStream.listen(
      (event) => playbackState.add(_buildState(event)),
    );
    _player.processingStateStream.listen((s) {
      if (s == ja.ProcessingState.completed) onCompleted?.call();
    });
  }

  Future<void> loadTrack(Track track, String url) async {
    mediaItem.add(MediaItem(
      id: track.id,
      title: track.title,
      artist: track.artistName,
      album: track.albumTitle,
      artUri: track.coverUrl.isNotEmpty ? Uri.tryParse(track.coverUrl) : null,
      duration: Duration(seconds: track.duration),
    ));
    await _player.setAudioSource(ja.AudioSource.uri(Uri.parse(url)));
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> skipToNext() async => onSkipNext?.call();

  @override
  Future<void> skipToPrevious() async => onSkipPrevious?.call();

  @override
  Future<void> stop() async {
    await _player.stop();
    await super.stop();
  }

  void dispose() => _player.dispose();

  PlaybackState _buildState(ja.PlaybackEvent event) {
    return PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        _player.playing ? MediaControl.pause : MediaControl.play,
        MediaControl.skipToNext,
      ],
      systemActions: const {MediaAction.seek},
      androidCompactActionIndices: const [0, 1, 2],
      processingState: {
        ja.ProcessingState.idle: AudioProcessingState.idle,
        ja.ProcessingState.loading: AudioProcessingState.loading,
        ja.ProcessingState.buffering: AudioProcessingState.buffering,
        ja.ProcessingState.ready: AudioProcessingState.ready,
        ja.ProcessingState.completed: AudioProcessingState.completed,
      }[_player.processingState]!,
      playing: _player.playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
    );
  }
}
