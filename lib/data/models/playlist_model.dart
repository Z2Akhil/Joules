import '../../domain/entities/playlist.dart';

class PlaylistModel extends Playlist {
  const PlaylistModel({
    required super.id,
    required super.title,
    super.description,
    super.pictureMedium,
    super.pictureXl,
    super.fans,
    super.tracksCount,
    super.tracks,
  });

  factory PlaylistModel.fromJson(Map<String, dynamic> json) {
    return PlaylistModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      pictureMedium: json['picture_medium'] as String?,
      pictureXl: json['picture_xl'] as String?,
      fans: json['fans'] as int?,
      tracksCount: json['nb_tracks'] as int?,
    );
  }
}
