import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../providers/music_providers.dart';
import '../providers/player_provider.dart';
import '../widgets/track_tile.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor:
            isDark ? AppColors.darkBackground : AppColors.lightBackground,
        appBar: AppBar(
          title: Text('Library',
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w700, color: textColor)),
          automaticallyImplyLeading: false,
          bottom: TabBar(
            tabs: const [
              Tab(text: 'Favorites'),
              Tab(text: 'Recently Played'),
            ],
            labelColor: AppColors.accent,
            unselectedLabelColor:
                isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            indicatorColor: AppColors.accent,
            indicatorSize: TabBarIndicatorSize.label,
          ),
        ),
        body: TabBarView(
          children: [
            _FavoritesTab(),
            _RecentTab(),
          ],
        ),
      ),
    );
  }
}

class _FavoritesTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    final currentId = ref.watch(playerProvider).currentTrack?.id;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (favorites.isEmpty) {
      return _EmptyState(
        icon: Icons.favorite_border_rounded,
        label: 'No favorites yet',
        sub: 'Heart a track to save it here',
        isDark: isDark,
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(top: 8, bottom: 100),
      itemCount: favorites.length,
      itemBuilder: (_, i) => TrackTile(
        track: favorites[i],
        isPlaying: favorites[i].id == currentId,
        index: i,
        onTap: () => ref
            .read(playerProvider.notifier)
            .playTrack(favorites[i], favorites, i),
      ),
    );
  }
}

class _RecentTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentlyPlayedProvider);
    final currentId = ref.watch(playerProvider).currentTrack?.id;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (recent.isEmpty) {
      return _EmptyState(
        icon: Icons.history_rounded,
        label: 'Nothing played yet',
        sub: 'Start listening to fill this up',
        isDark: isDark,
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(top: 8, bottom: 100),
      itemCount: recent.length,
      itemBuilder: (_, i) => TrackTile(
        track: recent[i],
        isPlaying: recent[i].id == currentId,
        index: i,
        onTap: () => ref
            .read(playerProvider.notifier)
            .playTrack(recent[i], recent, i),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sub;
  final bool isDark;

  const _EmptyState({
    required this.icon,
    required this.label,
    required this.sub,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon,
              size: 64,
              color: AppColors.accent.withValues(alpha: 0.3)),
          const SizedBox(height: 16),
          Text(
            label,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.darkText : AppColors.lightText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            sub,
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
