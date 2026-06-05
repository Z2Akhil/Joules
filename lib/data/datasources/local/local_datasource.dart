import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_constants.dart';
import '../../models/track_model.dart';

class LocalDatasource {
  final SharedPreferences _prefs;

  LocalDatasource(this._prefs);

  static Future<LocalDatasource> create() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalDatasource(prefs);
  }

  List<TrackModel> getFavorites() {
    final raw = _prefs.getStringList(AppConstants.favoritesKey) ?? [];
    return raw
        .map((e) => TrackModel.fromJson(jsonDecode(e) as Map<String, dynamic>))
        .toList();
  }

  Future<void> addFavorite(TrackModel track) async {
    final favorites = getFavorites();
    if (!favorites.any((t) => t.id == track.id)) {
      favorites.insert(0, track);
      await _saveFavorites(favorites);
    }
  }

  Future<void> removeFavorite(String trackId) async {
    final favorites = getFavorites()..removeWhere((t) => t.id == trackId);
    await _saveFavorites(favorites);
  }

  bool isFavorite(String trackId) {
    return getFavorites().any((t) => t.id == trackId);
  }

  Future<void> _saveFavorites(List<TrackModel> tracks) async {
    await _prefs.setStringList(
      AppConstants.favoritesKey,
      tracks.map((t) => jsonEncode(t.toJson())).toList(),
    );
  }

  List<TrackModel> getRecentlyPlayed() {
    final raw = _prefs.getStringList(AppConstants.recentlyPlayedKey) ?? [];
    return raw
        .map((e) => TrackModel.fromJson(jsonDecode(e) as Map<String, dynamic>))
        .toList();
  }

  Future<void> addToRecentlyPlayed(TrackModel track) async {
    final recent = getRecentlyPlayed()..removeWhere((t) => t.id == track.id);
    recent.insert(0, track);
    if (recent.length > AppConstants.maxRecentlyPlayed) {
      recent.removeLast();
    }
    await _prefs.setStringList(
      AppConstants.recentlyPlayedKey,
      recent.map((t) => jsonEncode(t.toJson())).toList(),
    );
  }
}
