import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../providers/music_providers.dart';
import '../providers/player_provider.dart';
import '../widgets/music_card.dart';
import '../widgets/shimmer_widgets.dart';
import '../widgets/track_tile.dart';
import 'album_detail_screen.dart';
import 'artist_detail_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  final _debounce = _Debouncer(milliseconds: 400);

  @override
  void dispose() {
    _controller.dispose();
    _debounce.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final shadowDark = isDark ? AppColors.darkShadowDark : AppColors.lightShadowDark;
    final shadowLight = isDark ? AppColors.darkShadowLight : AppColors.lightShadowLight;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final hintColor = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final query = ref.watch(searchQueryProvider);
    final resultsAsync = ref.watch(searchResultsProvider);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: Text('Search',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: textColor)),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Container(
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: shadowDark, offset: const Offset(4, 4), blurRadius: 10),
                  BoxShadow(color: shadowLight, offset: const Offset(-4, -4), blurRadius: 10),
                ],
              ),
              child: TextField(
                controller: _controller,
                onChanged: (v) => _debounce.run(
                  () => ref.read(searchQueryProvider.notifier).state = v,
                ),
                style: TextStyle(color: textColor, fontSize: 15),
                decoration: InputDecoration(
                  hintText: 'Songs, artists, albums…',
                  hintStyle: TextStyle(color: hintColor),
                  prefixIcon: Icon(Icons.search_rounded, color: hintColor),
                  suffixIcon: query.isNotEmpty
                      ? GestureDetector(
                          onTap: () {
                            _controller.clear();
                            ref.read(searchQueryProvider.notifier).state = '';
                          },
                          child: Icon(Icons.close_rounded, color: hintColor),
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
            ),
          ),
          // Results
          Expanded(
            child: query.isEmpty
                ? _EmptySearch()
                : resultsAsync.when(
                    loading: () => ListView.builder(
                      itemCount: 8,
                      itemBuilder: (_, i) => const TrackTileShimmer(),
                    ),
                    error: (e, _) => Center(
                      child: Text('Search failed',
                          style: TextStyle(color: AppColors.error)),
                    ),
                    data: (results) => _SearchResults(results: results),
                  ),
          ),
        ],
      ),
    );
  }
}

class _SearchResults extends ConsumerWidget {
  final SearchResults results;

  const _SearchResults({required this.results});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final currentId = ref.watch(playerProvider).currentTrack?.id;

    if (results.tracks.isEmpty && results.albums.isEmpty && results.artists.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 60, color: AppColors.accent.withValues(alpha: 0.4)),
            const SizedBox(height: 12),
            Text('No results found', style: TextStyle(color: textColor, fontSize: 16)),
          ],
        ),
      );
    }

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        if (results.tracks.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text('Songs',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700, color: textColor)),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, i) => TrackTile(
                track: results.tracks[i],
                isPlaying: results.tracks[i].id == currentId,
                onTap: () => ref.read(playerProvider.notifier).playTrack(
                      results.tracks[i],
                      results.tracks,
                      i,
                    ),
              ),
              childCount: results.tracks.length,
            ),
          ),
        ],
        if (results.albums.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text('Albums',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700, color: textColor)),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 190,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: results.albums.length,
                itemBuilder: (_, i) =>
                    AlbumCard(
                      album: results.albums[i],
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              AlbumDetailScreen(album: results.albums[i]),
                        ),
                      ),
                    ),
              ),
            ),
          ),
        ],
        if (results.artists.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text('Artists',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700, color: textColor)),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 150,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: results.artists.length,
                itemBuilder: (_, i) =>
                    ArtistCard(
                      artist: results.artists[i],
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              ArtistDetailScreen(artist: results.artists[i]),
                        ),
                      ),
                    ),
              ),
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }
}

class _EmptySearch extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.music_note_rounded,
              size: 72,
              color: AppColors.accent.withValues(alpha: 0.3)),
          const SizedBox(height: 16),
          Text(
            'Find your next favourite',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.darkText : AppColors.lightText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Search for songs, artists or albums',
            style: TextStyle(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Debouncer {
  final int milliseconds;
  _Debouncer({required this.milliseconds});

  Timer? _timer;

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: milliseconds), action);
  }

  void cancel() => _timer?.cancel();
}
