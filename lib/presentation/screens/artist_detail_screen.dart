import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/entities/artist.dart';
import '../providers/music_providers.dart';
import '../providers/player_provider.dart';
import '../widgets/shimmer_widgets.dart';
import '../widgets/track_tile.dart';
import 'player_screen.dart';

class ArtistDetailScreen extends ConsumerWidget {
  final Artist artist;

  const ArtistDetailScreen({super.key, required this.artist});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subColor =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final tracksAsync = ref.watch(artistTopTracksProvider(artist.id));
    final currentId = ref.watch(playerProvider).currentTrack?.id;

    return Scaffold(
      backgroundColor: bg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: bg,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor),
              onPressed: () => Navigator.of(context).pop(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  artist.pictureUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: artist.pictureUrl,
                          fit: BoxFit.cover,
                          errorWidget: (_, _, _) =>
                              Container(color: AppColors.darkSurface),
                        )
                      : Container(color: AppColors.darkSurface),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, bg],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    artist.name,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: textColor,
                    ),
                  ),
                  if (artist.fans != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '${_formatFans(artist.fans!)} fans',
                      style: TextStyle(fontSize: 14, color: subColor),
                    ),
                  ],
                  const SizedBox(height: 16),
                  tracksAsync.when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                    data: (tracks) => tracks.isEmpty
                        ? const SizedBox.shrink()
                        : GestureDetector(
                            onTap: () {
                              ref
                                  .read(playerProvider.notifier)
                                  .playTrack(tracks.first, tracks, 0);
                              if (context.mounted) _openPlayer(context);
                            },
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: AppColors.accentGradient,
                                ),
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        AppColors.accent.withValues(alpha: 0.4),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.play_arrow_rounded,
                                      color: Colors.white, size: 24),
                                  SizedBox(width: 8),
                                  Text(
                                    'Play All',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Top Tracks',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: subColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          tracksAsync.when(
            loading: () => SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, _) => const TrackTileShimmer(),
                childCount: 6,
              ),
            ),
            error: (_, _) => SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text('Could not load tracks',
                      style: TextStyle(color: subColor)),
                ),
              ),
            ),
            data: (tracks) {
              if (tracks.isEmpty) {
                return SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text('No tracks available',
                          style: TextStyle(color: subColor)),
                    ),
                  ),
                );
              }
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => TrackTile(
                    track: tracks[i],
                    isPlaying: tracks[i].id == currentId,
                    onTap: () {
                      ref
                          .read(playerProvider.notifier)
                          .playTrack(tracks[i], tracks, i);
                      if (context.mounted) _openPlayer(context);
                    },
                  ),
                  childCount: tracks.length,
                ),
              );
            },
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  String _formatFans(int fans) {
    if (fans >= 1000000) return '${(fans / 1000000).toStringAsFixed(1)}M';
    if (fans >= 1000) return '${(fans / 1000).toStringAsFixed(0)}K';
    return fans.toString();
  }
}

void _openPlayer(BuildContext context) {
  Navigator.of(context).push(
    PageRouteBuilder(
      settings: const RouteSettings(name: 'player'),
      pageBuilder: (_, _, _) => const PlayerScreen(),
      transitionsBuilder: (_, animation, _, child) => SlideTransition(
        position: animation.drive(
          Tween(begin: const Offset(0, 1), end: Offset.zero)
              .chain(CurveTween(curve: Curves.easeOutCubic)),
        ),
        child: child,
      ),
    ),
  );
}
