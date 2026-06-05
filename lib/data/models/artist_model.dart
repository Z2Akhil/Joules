import '../../domain/entities/artist.dart';

class ArtistModel extends Artist {
  const ArtistModel({
    required super.id,
    required super.name,
    super.pictureSmall,
    super.pictureMedium,
    super.pictureXl,
    super.fans,
    super.albumsCount,
  });

  // ── Jamendo artist ────────────────────────────────────────────────────────
  // Fields: id, name, image, joindate, website
  factory ArtistModel.fromJamendoJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? '';
    return ArtistModel(
      id:           id,
      name:         json['name'] as String? ?? '',
      pictureSmall:  _jImg(id, 100),
      pictureMedium: _jImg(id, 300),
      pictureXl:     _jImg(id, 600),
    );
  }

  static String? _jImg(String id, int size) {
    if (id.isEmpty) return null;
    return 'https://usercontent.jamendo.com?type=artist&id=$id&width=$size';
  }

  // ── Audius user ───────────────────────────────────────────────────────────
  factory ArtistModel.fromAudiusUserJson(Map<String, dynamic> json) {
    final pic = json['profile_picture'] as Map<String, dynamic>?;
    return ArtistModel(
      id:            json['id']   as String? ?? '',
      name:          json['name'] as String? ?? '',
      pictureSmall:  pic?['_150x150']   as String?,
      pictureMedium: pic?['_480x480']   as String?,
      pictureXl:     pic?['_1000x1000'] as String?,
      fans:          json['follower_count'] as int?,
      albumsCount:   json['album_count']    as int?,
    );
  }

  // ── Derived from a track (uses album art as proxy picture) ────────────────
  factory ArtistModel.fromTrackFields({
    required String id,
    required String name,
    String? pictureSmall,
    String? pictureMedium,
    String? pictureXl,
  }) =>
      ArtistModel(
        id: id, name: name,
        pictureSmall:  pictureSmall,
        pictureMedium: pictureMedium,
        pictureXl:     pictureXl,
      );
}
