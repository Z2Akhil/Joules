import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/artist_model.dart';
import '../../domain/entities/track.dart';
import '../../domain/entities/album.dart';
import '../../domain/entities/artist.dart';
import '../../domain/entities/playlist.dart';
import 'repository_providers.dart';

// ── Chart data ───────────────────────────────────────────────────────────────

final chartTracksProvider = FutureProvider<List<Track>>((ref) async {
  final repo = await ref.read(musicRepositoryAsyncProvider.future);
  return repo.getChartTracks(limit: 30);
});

final chartAlbumsProvider = FutureProvider<List<Album>>((ref) async {
  final repo = await ref.read(musicRepositoryAsyncProvider.future);
  return repo.getChartAlbums(limit: 20);
});

// Derived from chartTracksProvider — no extra API call
final chartArtistsProvider = FutureProvider<List<Artist>>((ref) async {
  final tracks = await ref.read(chartTracksProvider.future);
  final seen = <String>{};
  final artists = <ArtistModel>[];
  for (final t in tracks) {
    if (t.artistId.isNotEmpty && !seen.contains(t.artistId)) {
      seen.add(t.artistId);
      artists.add(ArtistModel.fromTrackFields(
        id: t.artistId,
        name: t.artistName,
        pictureSmall: t.coverMedium, // use medium as small proxy
        pictureMedium: t.coverMedium,
        pictureXl: t.coverXl,
      ));
      if (artists.length >= 20) break;
    }
  }
  return artists;
});

final chartPlaylistsProvider = FutureProvider<List<Playlist>>((ref) async {
  final repo = await ref.read(musicRepositoryAsyncProvider.future);
  return repo.getChartPlaylists(limit: 20);
});

final newReleasesProvider = FutureProvider<List<Track>>((ref) async {
  final repo = await ref.read(musicRepositoryAsyncProvider.future);
  return repo.getNewReleases(limit: 20);
});

// ── Favorites ─────────────────────────────────────────────────────────────────

final favoritesProvider =
    StateNotifierProvider<FavoritesNotifier, List<Track>>(
        (ref) => FavoritesNotifier(ref));

class FavoritesNotifier extends StateNotifier<List<Track>> {
  final Ref _ref;
  FavoritesNotifier(this._ref) : super([]) {
    _load();
  }

  Future<void> _load() async {
    final repo = await _ref.read(musicRepositoryAsyncProvider.future);
    state = await repo.getFavorites();
  }

  Future<void> toggle(Track track) async {
    final repo = await _ref.read(musicRepositoryAsyncProvider.future);
    if (state.any((t) => t.id == track.id)) {
      await repo.removeFavorite(track.id);
      state = state.where((t) => t.id != track.id).toList();
    } else {
      await repo.addFavorite(track);
      state = [track, ...state];
    }
  }

  bool isFavorite(String id) => state.any((t) => t.id == id);
}

// ── Recently played ───────────────────────────────────────────────────────────

final recentlyPlayedProvider =
    StateNotifierProvider<RecentlyPlayedNotifier, List<Track>>(
        (ref) => RecentlyPlayedNotifier(ref));

class RecentlyPlayedNotifier extends StateNotifier<List<Track>> {
  final Ref _ref;
  RecentlyPlayedNotifier(this._ref) : super([]) {
    _load();
  }

  Future<void> _load() async {
    final repo = await _ref.read(musicRepositoryAsyncProvider.future);
    state = await repo.getRecentlyPlayed();
  }

  Future<void> add(Track track) async {
    final repo = await _ref.read(musicRepositoryAsyncProvider.future);
    await repo.addToRecentlyPlayed(track);
    state = [track, ...state.where((t) => t.id != track.id)];
    if (state.length > 20) state = state.sublist(0, 20);
  }
}

// ── Search ────────────────────────────────────────────────────────────────────

final searchQueryProvider = StateProvider<String>((ref) => '');

final searchResultsProvider =
    FutureProvider.autoDispose<SearchResults>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.trim().isEmpty) return const SearchResults();

  final repo = await ref.read(musicRepositoryAsyncProvider.future);
  final results = await Future.wait([
    repo.searchTracks(query, limit: 25),
    repo.searchAlbums(query, limit: 10),
    repo.searchArtists(query, limit: 10),
  ]);

  return SearchResults(
    tracks: results[0] as List<Track>,
    albums: results[1] as List<Album>,
    artists: results[2] as List<Artist>,
  );
});

class SearchResults {
  final List<Track> tracks;
  final List<Album> albums;
  final List<Artist> artists;

  const SearchResults({
    this.tracks = const [],
    this.albums = const [],
    this.artists = const [],
  });
}

// ── Detail ────────────────────────────────────────────────────────────────────

final albumDetailProvider =
    FutureProvider.family<Album, String>((ref, id) async {
  final repo = await ref.read(musicRepositoryAsyncProvider.future);
  return repo.getAlbum(id);
});

final albumTracksProvider =
    FutureProvider.family<List<Track>, String>((ref, id) async {
  final repo = await ref.read(musicRepositoryAsyncProvider.future);
  return repo.getAlbumTracks(id);
});

final artistDetailProvider =
    FutureProvider.family<Artist, String>((ref, id) async {
  final repo = await ref.read(musicRepositoryAsyncProvider.future);
  return repo.getArtist(id);
});

final artistTopTracksProvider =
    FutureProvider.family<List<Track>, String>((ref, id) async {
  final repo = await ref.read(musicRepositoryAsyncProvider.future);
  return repo.getArtistTopTracks(id);
});
