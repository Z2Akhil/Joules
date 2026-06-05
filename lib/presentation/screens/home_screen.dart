import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/entities/track.dart';
import '../providers/music_providers.dart';
import '../providers/player_provider.dart';
import '../widgets/music_card.dart';
import '../widgets/shimmer_widgets.dart';
import '../widgets/track_tile.dart';
import 'album_detail_screen.dart';
import 'artist_detail_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    await Future.wait([
      ref.refresh(chartTracksProvider.future),
      ref.refresh(chartAlbumsProvider.future),
      ref.refresh(newReleasesProvider.future),
    ]);
    ref.invalidate(chartArtistsProvider);
    ref.invalidate(chartPlaylistsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;

    return RefreshIndicator(
      onRefresh: () => _refresh(ref),
      color: AppColors.accent,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      child: CustomScrollView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      slivers: [
        SliverAppBar(
          floating: true,
          snap: true,
          title: Row(children: [
            const Icon(Icons.headphones_rounded,
                color: AppColors.accent, size: 28),
            const SizedBox(width: 8),
            Text('Joules',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                    letterSpacing: -0.5)),
          ]),
          actions: [
            IconButton(
              icon: Icon(
                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                color: textColor,
              ),
              onPressed: () => ref.read(themeProvider.notifier).state =
                  !ref.read(themeProvider),
            ),
          ],
        ),
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              const _ChartTracksSection(),
              const _AlbumsSection(),
              const _ArtistsSection(),
              const _NewReleasesSection(),
              const _RecentlyPlayedSection(),
              const _FavoritesSection(),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ],
    ),
    );
  }
}

// ── Reusable section header ───────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(title,
          style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.darkText : AppColors.lightText)),
    );
  }
}

// ── Horizontal card carousel helper ──────────────────────────────────────────

class _CardCarousel extends StatelessWidget {
  final double height;
  final int count;
  final Widget Function(int) builder;

  const _CardCarousel({
    required this.height,
    required this.count,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: count,
        itemBuilder: (_, i) => builder(i),
      ),
    );
  }
}

// ── Top Charts ────────────────────────────────────────────────────────────────

class _ChartTracksSection extends ConsumerWidget {
  const _ChartTracksSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(chartTracksProvider);
    return async.when(
      loading: () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(title: 'Top Charts'),
          _CardCarousel(
              height: 190,
              count: 6,
              builder: (_) => const CardShimmer(width: 140)),
        ],
      ),
      error: (e, st) => const SizedBox.shrink(),
      data: (tracks) {
        if (tracks.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionHeader(title: 'Top Charts'),
            _CardCarousel(
              height: 190,
              count: tracks.length,
              builder: (i) => TrackCard(
                track: tracks[i],
                onTap: () => ref
                    .read(playerProvider.notifier)
                    .playTrack(tracks[i], tracks, i),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ── Top Albums ────────────────────────────────────────────────────────────────

class _AlbumsSection extends ConsumerWidget {
  const _AlbumsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(chartAlbumsProvider);
    return async.when(
      loading: () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(title: 'Top Albums'),
          _CardCarousel(
              height: 190,
              count: 5,
              builder: (_) => const CardShimmer(width: 140)),
        ],
      ),
      error: (e, st) => const SizedBox.shrink(),
      data: (albums) {
        if (albums.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionHeader(title: 'Top Albums'),
            _CardCarousel(
              height: 190,
              count: albums.length,
              builder: (i) => AlbumCard(
                album: albums[i],
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AlbumDetailScreen(album: albums[i]),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ── Top Artists ───────────────────────────────────────────────────────────────

class _ArtistsSection extends ConsumerWidget {
  const _ArtistsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(chartArtistsProvider);
    return async.when(
      loading: () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(title: 'Top Artists'),
          _CardCarousel(
              height: 145,
              count: 6,
              builder: (_) => const CardShimmer(width: 110, height: 145)),
        ],
      ),
      error: (e, st) => const SizedBox.shrink(),
      data: (artists) {
        if (artists.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionHeader(title: 'Top Artists'),
            _CardCarousel(
              height: 145,
              count: artists.length,
              builder: (i) => ArtistCard(
                artist: artists[i],
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ArtistDetailScreen(artist: artists[i]),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ── New Releases ──────────────────────────────────────────────────────────────

class _NewReleasesSection extends ConsumerWidget {
  const _NewReleasesSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(newReleasesProvider);
    return async.when(
      loading: () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(title: 'New Releases'),
          _CardCarousel(
              height: 190,
              count: 6,
              builder: (_) => const CardShimmer(width: 140)),
        ],
      ),
      error: (e, st) => const SizedBox.shrink(),
      data: (tracks) {
        if (tracks.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionHeader(title: 'New Releases'),
            _CardCarousel(
              height: 190,
              count: tracks.length,
              builder: (i) => TrackCard(
                track: tracks[i],
                onTap: () => ref
                    .read(playerProvider.notifier)
                    .playTrack(tracks[i], tracks, i),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ── Recently Played ───────────────────────────────────────────────────────────

class _RecentlyPlayedSection extends ConsumerWidget {
  const _RecentlyPlayedSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentlyPlayedProvider);
    if (recent.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(title: 'Recently Played'),
        _TrackList(tracks: recent),
      ],
    );
  }
}

// ── Favorites ─────────────────────────────────────────────────────────────────

class _FavoritesSection extends ConsumerWidget {
  const _FavoritesSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    if (favorites.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(title: 'Favorites'),
        _TrackList(tracks: favorites),
      ],
    );
  }
}

// ── Track list (vertical) ─────────────────────────────────────────────────────

class _TrackList extends ConsumerWidget {
  final List<Track> tracks;
  const _TrackList({required this.tracks});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentId = ref.watch(playerProvider).currentTrack?.id;
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: tracks.length.clamp(0, 6),
      itemBuilder: (_, i) => TrackTile(
        track: tracks[i],
        isPlaying: tracks[i].id == currentId,
        onTap: () =>
            ref.read(playerProvider.notifier).playTrack(tracks[i], tracks, i),
      ),
    );
  }
}
