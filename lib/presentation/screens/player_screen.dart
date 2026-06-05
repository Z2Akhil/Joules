import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../providers/music_providers.dart';
import '../providers/player_provider.dart';
import '../widgets/neumorphic_button.dart';
import '../widgets/seek_bar.dart';
import '../widgets/vinyl_animation.dart';

class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(playerProvider);
    final notifier = ref.read(playerProvider.notifier);
    final track = playerState.currentTrack;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (track == null) {
      return const Scaffold(
        body: Center(child: Text('No track playing')),
      );
    }

    final bg = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subColor = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SizedBox(
                height: 44,
                width: double.infinity,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Text(
                      'Now Playing',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: NeumorphicButton(
                        size: 44,
                        onTap: () => Navigator.of(context).pop(),
                        child: Icon(Icons.keyboard_arrow_down_rounded,
                            color: textColor, size: 26),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: _FavoriteButton(trackId: track.id),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Vinyl disc
            Center(
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.25),
                      blurRadius: 40,
                      spreadRadius: 8,
                    ),
                  ],
                ),
                child: VinylDisc(
                  imageUrl: track.coverUrl,
                  isPlaying: playerState.isPlaying,
                  size: 260,
                ),
              ),
            ),
            const SizedBox(height: 28),
            // Track info
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                children: [
                  Text(
                    track.title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    track.artistName,
                    style: TextStyle(
                      fontSize: 15,
                      color: AppColors.accent,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    track.albumTitle,
                    style: TextStyle(fontSize: 13, color: subColor),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Seek bar
            SeekBar(
              position: playerState.position,
              duration: playerState.duration,
              onSeek: notifier.seekTo,
            ),
            const SizedBox(height: 12),
            // Main controls
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Shuffle
                  NeumorphicButton(
                    size: 44,
                    onTap: notifier.toggleShuffle,
                    child: Icon(
                      Icons.shuffle_rounded,
                      size: 20,
                      color: playerState.isShuffled
                          ? AppColors.accent
                          : subColor,
                    ),
                  ),
                  // Previous
                  NeumorphicButton(
                    size: 52,
                    onTap: notifier.skipPrevious,
                    child: Icon(Icons.skip_previous_rounded,
                        color: textColor, size: 28),
                  ),
                  // Play/Pause
                  _PlayPauseButton(
                    isPlaying: playerState.isPlaying,
                    isBuffering: playerState.isBuffering,
                    onTap: notifier.togglePlayPause,
                  ),
                  // Next
                  NeumorphicButton(
                    size: 52,
                    onTap: notifier.skipNext,
                    child: Icon(Icons.skip_next_rounded,
                        color: textColor, size: 28),
                  ),
                  // Repeat
                  NeumorphicButton(
                    size: 44,
                    onTap: notifier.toggleRepeat,
                    child: Icon(
                      playerState.repeatMode == PlayerRepeatMode.one
                          ? Icons.repeat_one_rounded
                          : Icons.repeat_rounded,
                      size: 20,
                      color: playerState.repeatMode != PlayerRepeatMode.none
                          ? AppColors.accent
                          : subColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Queue button
            if (playerState.queue.isNotEmpty)
              GestureDetector(
                onTap: () => _showQueueSheet(context, ref),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.queue_music_rounded,
                        color: AppColors.accent, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      '${playerState.currentIndex + 1} / ${playerState.queue.length} in queue',
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.accent,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.expand_less_rounded,
                        color: AppColors.accent, size: 16),
                  ],
                ),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _PlayPauseButton extends StatelessWidget {
  final bool isPlaying;
  final bool isBuffering;
  final VoidCallback onTap;

  const _PlayPauseButton({
    required this.isPlaying,
    required this.isBuffering,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 68,
        height: 68,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: AppColors.accentGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.accent,
              blurRadius: 20,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: isBuffering
            ? const Padding(
                padding: EdgeInsets.all(18),
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation(Colors.white),
                ),
              )
            : Icon(
                isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: Colors.white,
                size: 36,
              ),
      ),
    );
  }
}

class _FavoriteButton extends ConsumerWidget {
  final String trackId;

  const _FavoriteButton({required this.trackId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFav = ref.watch(favoritesProvider).any((t) => t.id == trackId);
    final playerState = ref.read(playerProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return NeumorphicButton(
      size: 44,
      onTap: () {
        final track = playerState.currentTrack;
        if (track != null) {
          ref.read(favoritesProvider.notifier).toggle(track);
        }
      },
      child: Icon(
        isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        color: isFav ? AppColors.accentPink : (isDark ? AppColors.darkText : AppColors.lightText),
        size: 22,
      ),
    );
  }
}

void _showQueueSheet(BuildContext context, WidgetRef ref) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _QueueSheet(),
  );
}

class _QueueSheet extends ConsumerWidget {
  const _QueueSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(playerProvider);
    final queue = playerState.queue;
    final currentIndex = playerState.currentIndex;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subColor =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (_, controller) => Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: subColor.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  const Icon(Icons.queue_music_rounded,
                      color: AppColors.accent, size: 22),
                  const SizedBox(width: 10),
                  Text(
                    'Queue  (${queue.length})',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: controller,
                itemCount: queue.length,
                itemBuilder: (_, i) {
                  final track = queue[i];
                  final isCurrent = i == currentIndex;
                  return ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                    leading: Stack(
                      alignment: Alignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: track.coverUrl.isNotEmpty
                              ? Image.network(
                                  track.coverUrl,
                                  width: 46,
                                  height: 46,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => _artPlaceholder(),
                                )
                              : _artPlaceholder(),
                        ),
                        if (isCurrent)
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: Colors.black45,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.graphic_eq_rounded,
                                color: AppColors.accent, size: 20),
                          ),
                      ],
                    ),
                    title: Text(
                      track.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isCurrent ? AppColors.accent : textColor,
                        fontWeight:
                            isCurrent ? FontWeight.w700 : FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Text(
                      track.artistName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: subColor, fontSize: 12),
                    ),
                    onTap: () {
                      ref.read(playerProvider.notifier).jumpToQueueIndex(i);
                      Navigator.of(context).pop();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _artPlaceholder() => Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: AppColors.darkBackground,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.music_note, color: AppColors.accent, size: 20),
      );
}
