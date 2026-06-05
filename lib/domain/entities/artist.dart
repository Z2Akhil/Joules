import 'package:equatable/equatable.dart';

class Artist extends Equatable {
  final String id;
  final String name;
  final String? pictureSmall;
  final String? pictureMedium;
  final String? pictureXl;
  final int? fans;
  final int? albumsCount;

  const Artist({
    required this.id,
    required this.name,
    this.pictureSmall,
    this.pictureMedium,
    this.pictureXl,
    this.fans,
    this.albumsCount,
  });

  String get pictureUrl => pictureMedium ?? pictureSmall ?? pictureXl ?? '';

  @override
  List<Object?> get props => [id];
}
