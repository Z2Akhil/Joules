import '../../domain/entities/track.dart';

class TrackModel extends Track {
  const TrackModel({
    required super.id,
    required super.title,
    required super.artistName,
    required super.artistId,
    required super.albumTitle,
    required super.albumId,
    super.coverSmall,
    super.coverMedium,
    super.coverXl,
    super.previewUrl,
    required super.duration,
    super.rank,
  });

  // ── Jamendo (full songs, CC-licensed) ────────────────────────────────────
  // Fields: id, name, duration, artist_id, artist_name, album_id, album_name,
  //         image, audio (full MP3 stream URL), position
  factory TrackModel.fromJamendoJson(Map<String, dynamic> json) {
    return TrackModel(
      id:          json['id']?.toString() ?? '',
      title:       json['name']        as String? ?? '',
      artistName:  json['artist_name'] as String? ?? '',
      artistId:    json['artist_id']?.toString() ?? '',
      albumTitle:  json['album_name']  as String? ?? '',
      albumId:     json['album_id']?.toString() ?? '',
      coverSmall:  _jImg(json['album_id'], 100),
      coverMedium: _jImg(json['album_id'], 300),
      coverXl:     _jImg(json['album_id'], 600),
      previewUrl:  json['audio'] as String?,   // full song ✓
      duration:    json['duration'] as int? ?? 0,
      rank:        json['position'] as int? ?? 0,
    );
  }

  static String? _jImg(dynamic albumId, int size) {
    if (albumId == null) return null;
    return 'https://usercontent.jamendo.com?type=album&id=$albumId&width=$size';
  }

  // ── Audius (full songs) ───────────────────────────────────────────────────
  factory TrackModel.fromAudiusJson(Map<String, dynamic> json, String baseUrl) {
    final user    = json['user']    as Map<String, dynamic>? ?? {};
    final artwork = json['artwork'] as Map<String, dynamic>?;
    final id      = json['id']      as String? ?? '';
    return TrackModel(
      id:          id,
      title:       json['title'] as String? ?? '',
      artistName:  user['name']  as String? ?? '',
      artistId:    user['id']    as String? ?? '',
      albumTitle:  '',
      albumId:     '',
      coverSmall:  artwork?['_150x150']  as String?,
      coverMedium: artwork?['_480x480']  as String?,
      coverXl:     artwork?['_1000x1000'] as String?,
      previewUrl:  id.isNotEmpty
          ? '$baseUrl/v1/tracks/$id/stream?app_name=SoundWave'
          : null,
      duration:    _parseInt(json['duration']),
      rank:        _parseInt(json['play_count']),
    );
  }

  // ── JioSaavn search result (30s preview via vlink) ────────────────────────
  factory TrackModel.fromSaavnSearchJson(Map<String, dynamic> json) {
    final info   = json['more_info'] as Map<String, dynamic>? ?? {};
    final images = json['images']    as Map<String, dynamic>? ?? {};
    return TrackModel(
      id:          json['id']    as String? ?? '',
      title:       json['title'] as String? ?? '',
      artistName:  info['singers']   as String? ?? '',
      artistId:    '',
      albumTitle:  json['album']     as String? ?? '',
      albumId:     info['album_id']?.toString() ?? '',
      coverSmall:  images['50x50']   as String?,
      coverMedium: images['150x150'] as String?,
      coverXl:     images['500x500'] as String?,
      previewUrl:  info['vlink']     as String?,
      duration:    0,
    );
  }

  // ── Deezer (30s preview fallback) ─────────────────────────────────────────
  factory TrackModel.fromDeezerJson(Map<String, dynamic> json) {
    final artist = json['artist'] as Map<String, dynamic>? ?? {};
    final album  = json['album']  as Map<String, dynamic>? ?? {};
    return TrackModel(
      id:          (json['id'] ?? 0).toString(),
      title:       json['title']  as String? ?? '',
      artistName:  artist['name'] as String? ?? '',
      artistId:    (artist['id'] ?? '').toString(),
      albumTitle:  album['title'] as String? ?? '',
      albumId:     (album['id']  ?? '').toString(),
      coverSmall:  album['cover_small']  as String?,
      coverMedium: album['cover_medium'] as String?,
      coverXl:     album['cover_xl']     as String?,
      previewUrl:  json['preview'] as String?,
      duration:    _parseInt(json['duration']),
      rank:        _parseInt(json['rank']),
    );
  }

  // ── Persistence ───────────────────────────────────────────────────────────
  Map<String, dynamic> toJson() => {
        'id': id, 'title': title,
        'artistName': artistName, 'artistId': artistId,
        'albumTitle': albumTitle, 'albumId': albumId,
        'coverSmall': coverSmall, 'coverMedium': coverMedium, 'coverXl': coverXl,
        'previewUrl': previewUrl, 'duration': duration, 'rank': rank,
      };

  factory TrackModel.fromJson(Map<String, dynamic> json) => TrackModel(
        id:          json['id']?.toString()       ?? '',
        title:       json['title']       as String? ?? '',
        artistName:  json['artistName']  as String? ?? '',
        artistId:    json['artistId']?.toString()  ?? '',
        albumTitle:  json['albumTitle']  as String? ?? '',
        albumId:     json['albumId']?.toString()   ?? '',
        coverSmall:  json['coverSmall']  as String?,
        coverMedium: json['coverMedium'] as String?,
        coverXl:     json['coverXl']     as String?,
        previewUrl:  json['previewUrl']  as String?,
        duration:    json['duration'] as int? ?? 0,
        rank:        json['rank']     as int? ?? 0,
      );

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString()) ?? 0;
  }
}
