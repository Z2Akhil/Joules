import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart' as ja;
import '../../core/audio/joules_audio_handler.dart';
import '../../domain/entities/track.dart';
import 'music_providers.dart';
import 'repository_providers.dart';

enum PlayerRepeatMode { none, all, one }

class PlayerState {
  final Track? currentTrack;
  final List<Track> queue;
  final int currentIndex;
  final bool isPlaying;
  final bool isBuffering;
  final Duration position;
  final Duration duration;
  final bool isShuffled;
  final PlayerRepeatMode repeatMode;
  final String? error;

  const PlayerState({
    this.currentTrack,
    this.queue = const [],
    this.currentIndex = 0,
    this.isPlaying = false,
    this.isBuffering = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.isShuffled = false,
    this.repeatMode = PlayerRepeatMode.none,
    this.error,
  });

  double get progress {
    if (duration.inMilliseconds == 0) return 0;
    return position.inMilliseconds / duration.inMilliseconds;
  }

  PlayerState copyWith({
    Track? currentTrack,
    List<Track>? queue,
    int? currentIndex,
    bool? isPlaying,
    bool? isBuffering,
    Duration? position,
    Duration? duration,
    bool? isShuffled,
    PlayerRepeatMode? repeatMode,
    String? error,
  }) {
    return PlayerState(
      currentTrack: currentTrack ?? this.currentTrack,
      queue: queue ?? this.queue,
      currentIndex: currentIndex ?? this.currentIndex,
      isPlaying: isPlaying ?? this.isPlaying,
      isBuffering: isBuffering ?? this.isBuffering,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      isShuffled: isShuffled ?? this.isShuffled,
      repeatMode: repeatMode ?? this.repeatMode,
      error: error,
    );
  }
}

class PlayerNotifier extends StateNotifier<PlayerState> {
  final JoulesAudioHandler _handler;
  final Ref _ref;

  PlayerNotifier(this._handler, this._ref) : super(const PlayerState()) {
    _handler.onSkipNext = skipNext;
    _handler.onSkipPrevious = skipPrevious;
    _handler.onCompleted = _onTrackCompleted;

    _handler.playerStateStream.listen((ps) {
      state = state.copyWith(
        isPlaying: ps.playing,
        isBuffering: ps.processingState == ja.ProcessingState.buffering ||
            ps.processingState == ja.ProcessingState.loading,
      );
    });
    _handler.positionStream.listen((pos) {
      state = state.copyWith(position: pos);
    });
    _handler.durationStream.listen((dur) {
      if (dur != null) state = state.copyWith(duration: dur);
    });
  }

  void _onTrackCompleted() {
    switch (state.repeatMode) {
      case PlayerRepeatMode.one:
        _handler.seek(Duration.zero);
        _handler.play();
      case PlayerRepeatMode.all:
        skipNext();
      case PlayerRepeatMode.none:
        if (state.currentIndex < state.queue.length - 1) {
          skipNext();
        } else {
          state = state.copyWith(isPlaying: false);
        }
    }
  }

  Future<void> playTrack(Track track, List<Track> queue, int index) async {
    state = state.copyWith(
      currentTrack: track,
      queue: queue,
      currentIndex: index,
      isBuffering: true,
      error: null,
    );

    String? streamUrl = track.previewUrl;

    if (streamUrl == null || streamUrl.isEmpty) {
      try {
        final repo = await _ref.read(musicRepositoryAsyncProvider.future);
        streamUrl = await repo.resolveStreamUrl(track.id);
      } catch (_) {}
    }

    if (streamUrl == null || streamUrl.isEmpty) {
      state = state.copyWith(
          isBuffering: false,
          error: 'Stream not available for "${track.title}"');
      return;
    }

    await _ref.read(recentlyPlayedProvider.notifier).add(track);
    try {
      await _handler.loadTrack(track, streamUrl);
      await _handler.play();
    } catch (_) {
      state = state.copyWith(isBuffering: false, error: 'Playback error');
    }
  }

  Future<void> togglePlayPause() async {
    if (_handler.isPlaying) {
      await _handler.pause();
    } else {
      await _handler.play();
    }
  }

  Future<void> skipNext() async {
    final queue = state.queue;
    if (queue.isEmpty) return;
    final nextIndex = (state.currentIndex + 1) % queue.length;
    await playTrack(queue[nextIndex], queue, nextIndex);
  }

  Future<void> skipPrevious() async {
    if (state.position.inSeconds > 3) {
      await _handler.seek(Duration.zero);
      return;
    }
    final queue = state.queue;
    if (queue.isEmpty) return;
    final prevIndex = (state.currentIndex - 1 + queue.length) % queue.length;
    await playTrack(queue[prevIndex], queue, prevIndex);
  }

  Future<void> seekTo(Duration position) => _handler.seek(position);

  Future<void> jumpToQueueIndex(int index) async {
    final queue = state.queue;
    if (index < 0 || index >= queue.length) return;
    await playTrack(queue[index], queue, index);
  }

  void toggleShuffle() {
    state = state.copyWith(isShuffled: !state.isShuffled);
  }

  void toggleRepeat() {
    final next = PlayerRepeatMode.values[
        (state.repeatMode.index + 1) % PlayerRepeatMode.values.length];
    state = state.copyWith(repeatMode: next);
  }

  @override
  void dispose() {
    _handler.dispose();
    super.dispose();
  }
}

final audioHandlerProvider = Provider<JoulesAudioHandler>(
  (_) => throw UnimplementedError('override in main'),
);

final playerProvider = StateNotifierProvider<PlayerNotifier, PlayerState>(
  (ref) => PlayerNotifier(ref.read(audioHandlerProvider), ref),
);

final themeProvider = StateProvider<bool>((ref) => true);
