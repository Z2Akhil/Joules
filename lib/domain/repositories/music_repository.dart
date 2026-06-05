import '../entities/track.dart';
import '../entities/album.dart';
import '../entities/artist.dart';
import '../entities/playlist.dart';

abstract class MusicRepository {
  Future<List<Track>> getChartTracks({int limit = 30});
  Future<List<Album>> getChartAlbums({int limit = 20});
  Future<List<Artist>> getChartArtists({int limit = 20});
  Future<List<Playlist>> getChartPlaylists({int limit = 20});
  Future<List<Track>> getNewReleases({int limit = 20});
  Future<List<Track>> searchTracks(String query, {int limit = 30});
  Future<List<Album>> searchAlbums(String query, {int limit = 20});
  Future<List<Artist>> searchArtists(String query, {int limit = 20});
  Future<Album> getAlbum(String id);
  Future<List<Track>> getAlbumTracks(String albumId);
  Future<Artist> getArtist(String id);
  Future<List<Track>> getArtistTopTracks(String id);

  // Local
  Future<List<Track>> getFavorites();
  Future<void> addFavorite(Track track);
  Future<void> removeFavorite(String trackId);
  Future<bool> isFavorite(String trackId);
  Future<List<Track>> getRecentlyPlayed();
  Future<void> addToRecentlyPlayed(Track track);

  /// Fetch the best-quality stream URL for a track ID (called lazily on play).
  Future<String?> resolveStreamUrl(String trackId);
}
