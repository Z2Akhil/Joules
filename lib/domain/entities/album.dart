import 'package:equatable/equatable.dart';

class Album extends Equatable {
  final String id;
  final String title;
  final String artistName;
  final String? coverSmall;
  final String? coverMedium;
  final String? coverXl;
  final int? tracksCount;
  final String? releaseDate;
  final List<dynamic> tracks;

  const Album({
    required this.id,
    required this.title,
    required this.artistName,
    this.coverSmall,
    this.coverMedium,
    this.coverXl,
    this.tracksCount,
    this.releaseDate,
    this.tracks = const [],
  });

  String get coverUrl => coverMedium ?? coverSmall ?? coverXl ?? '';

  @override
  List<Object?> get props => [id];
}
