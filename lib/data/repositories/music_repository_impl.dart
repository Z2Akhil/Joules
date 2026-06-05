import '../../domain/entities/track.dart';
import '../../domain/entities/album.dart';
import '../../domain/entities/artist.dart';
import '../../domain/entities/playlist.dart';
import '../../domain/repositories/music_repository.dart';
import '../datasources/remote/deezer_datasource.dart';
import '../datasources/local/local_datasource.dart';
import '../models/track_model.dart';

TrackModel _asModel(Track t) => t is TrackModel
    ? t
    : TrackModel(
        id: t.id,
        title: t.title,
        artistName: t.artistName,
        artistId: t.artistId,
        albumTitle: t.albumTitle,
        albumId: t.albumId,
        coverSmall: t.coverSmall,
        coverMedium: t.coverMedium,
        coverXl: t.coverXl,
        previewUrl: t.previewUrl,
        duration: t.duration,
        rank: t.rank,
      );

class MusicRepositoryImpl implements MusicRepository {
  final DeezerDatasource _remote;
  final LocalDatasource _local;

  MusicRepositoryImpl(this._remote, this._local);

  @override
  Future<List<Track>> getChartTracks({int limit = 30}) =>
      _remote.getChartTracks(limit: limit);

  @override
  Future<List<Album>> getChartAlbums({int limit = 20}) =>
      _remote.getChartAlbums(limit: limit);

  @override
  Future<List<Artist>> getChartArtists({int limit = 20}) =>
      _remote.getChartArtists(limit: limit);

  @override
  Future<List<Playlist>> getChartPlaylists({int limit = 20}) =>
      _remote.getChartPlaylists(limit: limit);

  @override
  Future<List<Track>> getNewReleases({int limit = 20}) =>
      _remote.getNewReleases(limit: limit);

  @override
  Future<List<Track>> searchTracks(String query, {int limit = 30}) =>
      _remote.search(query, limit: limit);

  @override
  Future<List<Album>> searchAlbums(String query, {int limit = 20}) =>
      _remote.searchAlbums(query, limit: limit);

  @override
  Future<List<Artist>> searchArtists(String query, {int limit = 20}) =>
      _remote.searchArtists(query, limit: limit);

  @override
  Future<Album> getAlbum(String id) => _remote.getAlbum(id);

  @override
  Future<List<Track>> getAlbumTracks(String albumId) =>
      _remote.getAlbumTracks(albumId);

  @override
  Future<Artist> getArtist(String id) => _remote.getArtist(id);

  @override
  Future<List<Track>> getArtistTopTracks(String id) =>
      _remote.getArtistTopTracks(id);

  @override
  Future<List<Track>> getFavorites() async => _local.getFavorites();

  @override
  Future<void> addFavorite(Track track) =>
      _local.addFavorite(_asModel(track));

  @override
  Future<void> removeFavorite(String trackId) =>
      _local.removeFavorite(trackId);

  @override
  Future<bool> isFavorite(String trackId) async =>
      _local.isFavorite(trackId);

  @override
  Future<List<Track>> getRecentlyPlayed() async => _local.getRecentlyPlayed();

  @override
  Future<void> addToRecentlyPlayed(Track track) =>
      _local.addToRecentlyPlayed(_asModel(track));

  @override
  Future<String?> resolveStreamUrl(String trackId) =>
      _remote.resolveStreamUrl(trackId);
}
