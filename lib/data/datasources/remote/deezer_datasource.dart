import 'dart:math';
import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/dio_client.dart';
import '../../models/track_model.dart';
import '../../models/album_model.dart';
import '../../models/artist_model.dart';
import '../../models/playlist_model.dart';

final _rng = Random();

// Source priority:
//   1. Jamendo  — full CC-licensed songs, no geo-restrictions, 320kbps
//   2. Audius   — full indie/electronic songs, decentralised
class DeezerDatasource {
  final Dio _dio;

  static const _j   = ApiConstants.jamendoBase;
  static const _key = ApiConstants.jamendoClientId;
  static const _app = ApiConstants.audiusApp;

  String? _audiusNode;

  DeezerDatasource() : _dio = DioClient.instance;

  // ── Jamendo helpers ───────────────────────────────────────────────────────

  bool get _hasJamendoKey =>
      _key.isNotEmpty && _key != 'YOUR_JAMENDO_CLIENT_ID';

  Map<String, dynamic> _jParams(Map<String, dynamic> extra) => {
        'client_id': _key,
        'format': 'json',
        'audioformat': 'mp32',
        ...extra,
      };

  Future<List<TrackModel>> _jamendoTracks(
      Map<String, dynamic> params) async {
    if (!_hasJamendoKey) return [];
    try {
      final r = await _dio.get('$_j/tracks/', queryParameters: _jParams(params));
      if (r.data['headers']['status'] != 'success') return [];
      final results = r.data['results'] as List? ?? [];
      return results
          .map((e) => TrackModel.fromJamendoJson(e as Map<String, dynamic>))
          .where((t) => t.previewUrl != null && t.previewUrl!.isNotEmpty)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<AlbumModel>> _jamendoAlbums(
      Map<String, dynamic> params) async {
    if (!_hasJamendoKey) return [];
    try {
      final r = await _dio.get('$_j/albums/', queryParameters: _jParams(params));
      if (r.data['headers']['status'] != 'success') return [];
      final results = r.data['results'] as List? ?? [];
      return results
          .map((e) => AlbumModel.fromJamendoJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<ArtistModel>> _jamendoArtists(
      Map<String, dynamic> params) async {
    if (!_hasJamendoKey) return [];
    try {
      final r =
          await _dio.get('$_j/artists/', queryParameters: _jParams(params));
      if (r.data['headers']['status'] != 'success') return [];
      final results = r.data['results'] as List? ?? [];
      return results
          .map((e) => ArtistModel.fromJamendoJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  // ── Audius helpers ────────────────────────────────────────────────────────

  Future<String> _getAudiusNode() async {
    if (_audiusNode != null) return _audiusNode!;
    for (final node in ApiConstants.audiusNodes) {
      try {
        final r = await _dio
            .get('$node/v1/tracks/trending',
                queryParameters: {'app_name': _app, 'limit': 1})
            .timeout(const Duration(seconds: 6));
        if (r.data['data'] is List) {
          _audiusNode = node;
          return node;
        }
      } catch (_) {}
    }
    _audiusNode = ApiConstants.audiusNodes.first;
    return _audiusNode!;
  }

  Future<List<TrackModel>> _audiusTrending(
      {required int limit, String? time}) async {
    try {
      final n = await _getAudiusNode();
      final params = <String, dynamic>{'app_name': _app, 'limit': limit};
      if (time != null) params['time'] = time;
      final r = await _dio.get('$n/v1/tracks/trending', queryParameters: params);
      final data = r.data['data'];
      if (data is List && data.isNotEmpty) {
        return data
            .where((e) => e['is_streamable'] != false)
            .map((e) =>
                TrackModel.fromAudiusJson(e as Map<String, dynamic>, n))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Future<List<TrackModel>> _audiusSearch(String query,
      {required int limit}) async {
    try {
      final n = await _getAudiusNode();
      final r = await _dio.get('$n/v1/tracks/search',
          queryParameters: {'app_name': _app, 'query': query, 'limit': limit});
      final data = r.data['data'];
      if (data is List && data.isNotEmpty) {
        return data
            .where((e) => e['is_streamable'] != false)
            .map((e) =>
                TrackModel.fromAudiusJson(e as Map<String, dynamic>, n))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  // ── Chart Tracks ─────────────────────────────────────────────────────────

  Future<List<TrackModel>> getChartTracks({int limit = 30}) async {
    final offset = _rng.nextInt(200);
    final j = await _jamendoTracks({'limit': limit, 'offset': offset, 'order': 'popularity_total'});
    if (j.isNotEmpty) return j;
    return _audiusTrending(limit: limit);
  }

  // ── Chart Albums ─────────────────────────────────────────────────────────

  Future<List<AlbumModel>> getChartAlbums({int limit = 20}) async {
    // 1 — Jamendo popular albums
    final offset = _rng.nextInt(100);
    final j = await _jamendoAlbums({'limit': limit, 'offset': offset, 'order': 'popularity_total'});
    if (j.isNotEmpty) return j;

    // 2 — Audius trending playlists
    try {
      final n = await _getAudiusNode();
      final r = await _dio.get('$n/v1/playlists/trending',
          queryParameters: {'app_name': _app, 'limit': limit});
      final data = r.data['data'];
      if (data is List && data.isNotEmpty) {
        return data
            .map((e) => AlbumModel.fromAudiusPlaylistJson(
                e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}

    // 3 — Apple RSS
    try {
      final r = await _dio.get(
          '${ApiConstants.rssBase}${ApiConstants.topAlbumsRss}');
      final results = r.data['feed']['results'];
      if (results is List && results.isNotEmpty) {
        return results
            .take(limit)
            .map((e) =>
                AlbumModel.fromItunesRssJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  // ── Chart Artists ─────────────────────────────────────────────────────────

  Future<List<ArtistModel>> getChartArtists({int limit = 20}) async {
    // 1 — Jamendo popular artists
    final j = await _jamendoArtists({'limit': limit, 'order': 'popularity_total'});
    if (j.isNotEmpty) return j;

    // 2 — Derived from Audius trending tracks
    final tracks = await _audiusTrending(limit: 50);
    final seen = <String>{};
    final artists = <ArtistModel>[];
    for (final t in tracks) {
      if (t.artistId.isNotEmpty && !seen.contains(t.artistId)) {
        seen.add(t.artistId);
        artists.add(ArtistModel.fromTrackFields(
          id: t.artistId, name: t.artistName,
          pictureSmall: t.coverSmall, pictureMedium: t.coverMedium,
          pictureXl: t.coverXl,
        ));
        if (artists.length >= limit) break;
      }
    }
    return artists;
  }

  Future<List<PlaylistModel>> getChartPlaylists({int limit = 20}) async => [];

  // ── New Releases ─────────────────────────────────────────────────────────

  Future<List<TrackModel>> getNewReleases({int limit = 20}) async {
    final offset = _rng.nextInt(100);
    final j = await _jamendoTracks({'limit': limit, 'offset': offset, 'order': 'releasedate'});
    if (j.isNotEmpty) return j;
    return _audiusTrending(limit: limit, time: 'week');
  }

  // ── Search ────────────────────────────────────────────────────────────────

  Future<List<TrackModel>> search(String query, {int limit = 30}) async {
    final results = await Future.wait([
      _jamendoTracks({'limit': limit, 'search': query}),
      _audiusSearch(query, limit: limit),
    ]);
    final seen = <String>{};
    return [...results[0], ...results[1]]
        .where((t) => seen.add(t.id))
        .toList();
  }

  Future<List<AlbumModel>> searchAlbums(String query, {int limit = 20}) async {
    final audiusAlbums = Future(() async {
      try {
        final n = await _getAudiusNode();
        final r = await _dio.get('$n/v1/playlists/search',
            queryParameters: {'app_name': _app, 'query': query, 'limit': limit});
        final data = r.data['data'];
        if (data is List) {
          return data
              .map((e) => AlbumModel.fromAudiusPlaylistJson(e as Map<String, dynamic>))
              .toList();
        }
      } catch (_) {}
      return <AlbumModel>[];
    });

    final results = await Future.wait([
      _jamendoAlbums({'limit': limit, 'namesearch': query}),
      audiusAlbums,
    ]);
    final seen = <String>{};
    return [...results[0], ...results[1]]
        .where((a) => seen.add(a.id))
        .toList();
  }

  Future<List<ArtistModel>> searchArtists(String query,
      {int limit = 20}) async {
    final audiusArtists = Future(() async {
      try {
        final n = await _getAudiusNode();
        final r = await _dio.get('$n/v1/users/search',
            queryParameters: {'app_name': _app, 'query': query, 'limit': limit});
        final data = r.data['data'];
        if (data is List) {
          return data
              .map((e) => ArtistModel.fromAudiusUserJson(e as Map<String, dynamic>))
              .toList();
        }
      } catch (_) {}
      return <ArtistModel>[];
    });

    final results = await Future.wait([
      _jamendoArtists({'limit': limit, 'namesearch': query}),
      audiusArtists,
    ]);
    final seen = <String>{};
    return [...results[0], ...results[1]]
        .where((a) => seen.add(a.id))
        .toList();
  }

  // ── Detail ────────────────────────────────────────────────────────────────

  Future<AlbumModel> getAlbum(String id) async {
    if (_hasJamendoKey) {
      try {
        final r = await _dio.get('$_j/albums/',
            queryParameters: _jParams({'id': id}));
        if (r.data['headers']['status'] == 'success') {
          final results = r.data['results'] as List? ?? [];
          if (results.isNotEmpty) {
            return AlbumModel.fromJamendoJson(
                results.first as Map<String, dynamic>);
          }
        }
      } catch (_) {}
    }
    return const AlbumModel(id: '', title: 'Unknown', artistName: '');
  }

  Future<ArtistModel> getArtist(String id) async {
    if (_hasJamendoKey) {
      try {
        final r = await _dio.get('$_j/artists/',
            queryParameters: _jParams({'id': id}));
        if (r.data['headers']['status'] == 'success') {
          final results = r.data['results'] as List? ?? [];
          if (results.isNotEmpty) {
            return ArtistModel.fromJamendoJson(
                results.first as Map<String, dynamic>);
          }
        }
      } catch (_) {}
    }
    return ArtistModel.fromTrackFields(id: id, name: 'Unknown');
  }

  Future<List<TrackModel>> getAlbumTracks(String albumId) async {
    final j = await _jamendoTracks({'album_id': albumId, 'limit': 50});
    if (j.isNotEmpty) return j;
    return _audiusTrending(limit: 20);
  }

  Future<List<TrackModel>> getArtistTopTracks(String id) async {
    final j = await _jamendoTracks(
        {'artist_id': id, 'limit': 20, 'order': 'popularity_total'});
    if (j.isNotEmpty) return j;
    return _audiusTrending(limit: 20);
  }

  // ── Stream URL resolver (not needed — both sources embed URLs directly) ───

  Future<String?> resolveStreamUrl(String trackId) async => null;
}
