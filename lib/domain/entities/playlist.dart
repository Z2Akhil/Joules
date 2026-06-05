import 'package:equatable/equatable.dart';
import 'track.dart';

class Playlist extends Equatable {
  final String id;
  final String title;
  final String? description;
  final String? pictureMedium;
  final String? pictureXl;
  final int? fans;
  final int? tracksCount;
  final List<Track> tracks;

  const Playlist({
    required this.id,
    required this.title,
    this.description,
    this.pictureMedium,
    this.pictureXl,
    this.fans,
    this.tracksCount,
    this.tracks = const [],
  });

  String get coverUrl => pictureMedium ?? pictureXl ?? '';

  @override
  List<Object?> get props => [id];
}
