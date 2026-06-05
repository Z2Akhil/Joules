import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../providers/player_provider.dart';
import '../screens/player_screen.dart';

class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(playerProvider);
    final track = playerState.currentTrack;
    if (track == null) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final shadowDark = isDark ? AppColors.darkShadowDark : AppColors.lightShadowDark;
    final shadowLight = isDark ? AppColors.darkShadowLight : AppColors.lightShadowLight;

    return GestureDetector(
      onTap: () {
        if (ModalRoute.of(context)?.settings.name == 'player') return;
        Navigator.of(context).push(
          PageRouteBuilder(
            settings: const RouteSettings(name: 'player'),
            pageBuilder: (context, animation, secondary) =>
                const PlayerScreen(),
            transitionsBuilder: (context, animation, secondary, child) {
              return SlideTransition(
                position: animation.drive(
                  Tween(begin: const Offset(0, 1), end: Offset.zero)
                      .chain(CurveTween(curve: Curves.easeOutCubic)),
                ),
                child: child,
              );
            },
          ),
        );
      },
      child: Container(
        height: 72,
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(color: shadowDark, offset: const Offset(4, 4), blurRadius: 10),
            BoxShadow(color: shadowLight, offset: const Offset(-4, -4), blurRadius: 10),
          ],
        ),
        child: Stack(
          children: [
            // Progress bar at bottom
            Positioned(
              bottom: 0,
              left: 16,
              right: 16,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(18)),
                child: LinearProgressIndicator(
                  value: playerState.progress,
                  backgroundColor: Colors.transparent,
                  valueColor: const AlwaysStoppedAnimation(AppColors.accent),
                  minHeight: 2,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  // Album art
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: CachedNetworkImage(
                      imageUrl: track.coverUrl,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      memCacheWidth: 96,
                      errorWidget: (context, url, error) => Container(
                        width: 48,
                        height: 48,
                        color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
                        child: const Icon(Icons.music_note, color: AppColors.accent, size: 20),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Track info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          track.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isDark ? AppColors.darkText : AppColors.lightText,
                          ),
                        ),
                        Text(
                          track.artistName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Controls
                  _MiniControl(
                    icon: Icons.skip_previous_rounded,
                    onTap: () => ref.read(playerProvider.notifier).skipPrevious(),
                    isDark: isDark,
                  ),
                  const SizedBox(width: 4),
                  _MiniControl(
                    icon: playerState.isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    onTap: () => ref.read(playerProvider.notifier).togglePlayPause(),
                    isDark: isDark,
                    size: 36,
                  ),
                  const SizedBox(width: 4),
                  _MiniControl(
                    icon: Icons.skip_next_rounded,
                    onTap: () => ref.read(playerProvider.notifier).skipNext(),
                    isDark: isDark,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniControl extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isDark;
  final double size;

  const _MiniControl({
    required this.icon,
    required this.onTap,
    required this.isDark,
    this.size = 30,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: Icon(
          icon,
          size: size * 0.7,
          color: isDark ? AppColors.darkText : AppColors.lightText,
        ),
      ),
    );
  }
}
