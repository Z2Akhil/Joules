import 'package:equatable/equatable.dart';

class Track extends Equatable {
  final String id;
  final String title;
  final String artistName;
  final String artistId;
  final String albumTitle;
  final String albumId;
  final String? coverSmall;
  final String? coverMedium;
  final String? coverXl;
  final String? previewUrl;
  final int duration;
  final int rank;

  const Track({
    required this.id,
    required this.title,
    required this.artistName,
    required this.artistId,
    required this.albumTitle,
    required this.albumId,
    this.coverSmall,
    this.coverMedium,
    this.coverXl,
    this.previewUrl,
    required this.duration,
    this.rank = 0,
  });

  String get durationFormatted {
    final m = duration ~/ 60;
    final s = duration % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  String get coverUrl => coverMedium ?? coverSmall ?? coverXl ?? '';

  @override
  List<Object?> get props => [id];
}
