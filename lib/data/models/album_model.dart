import '../../domain/entities/album.dart';

class AlbumModel extends Album {
  const AlbumModel({
    required super.id,
    required super.title,
    required super.artistName,
    super.coverSmall,
    super.coverMedium,
    super.coverXl,
    super.tracksCount,
    super.releaseDate,
    super.tracks,
  });

  // ── Jamendo album ─────────────────────────────────────────────────────────
  // Fields: id, name, releasedate, artist_id, artist_name, image
  factory AlbumModel.fromJamendoJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? '';
    return AlbumModel(
      id:          id,
      title:       json['name']        as String? ?? '',
      artistName:  json['artist_name'] as String? ?? '',
      coverSmall:  _jImg(id, 100),
      coverMedium: _jImg(id, 300),
      coverXl:     _jImg(id, 600),
      releaseDate: json['releasedate'] as String?,
    );
  }

  static String? _jImg(String id, int size) {
    if (id.isEmpty) return null;
    return 'https://usercontent.jamendo.com?type=album&id=$id&width=$size';
  }

  // ── Audius playlist ───────────────────────────────────────────────────────
  factory AlbumModel.fromAudiusPlaylistJson(Map<String, dynamic> json) {
    final user    = json['user']    as Map<String, dynamic>? ?? {};
    final artwork = json['artwork'] as Map<String, dynamic>?;
    return AlbumModel(
      id:          json['id']?.toString() ?? '',
      title:       json['playlist_name'] as String? ?? '',
      artistName:  user['name']          as String? ?? '',
      coverSmall:  artwork?['_150x150']   as String?,
      coverMedium: artwork?['_480x480']   as String?,
      coverXl:     artwork?['_1000x1000'] as String?,
      tracksCount: json['track_count'] as int?,
    );
  }

  // ── Apple RSS ─────────────────────────────────────────────────────────────
  factory AlbumModel.fromItunesRssJson(Map<String, dynamic> json) {
    final raw = json['artworkUrl100'] as String? ?? '';
    return AlbumModel(
      id:          json['id']?.toString() ?? '',
      title:       json['name']       as String? ?? '',
      artistName:  json['artistName'] as String? ?? '',
      coverSmall:  raw.isEmpty ? null : raw.replaceAll('100x100bb', '200x200bb'),
      coverMedium: raw.isEmpty ? null : raw.replaceAll('100x100bb', '400x400bb'),
      coverXl:     raw.isEmpty ? null : raw.replaceAll('100x100bb', '600x600bb'),
      releaseDate: json['releaseDate'] as String?,
    );
  }
}
