import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesProvider with ChangeNotifier {
  List<String> _favoriteIds = [];
  bool _isLoading = true;

  List<String> get favoriteIds => _favoriteIds;
  bool get isLoading => _isLoading;

  FavoritesProvider() {
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    _favoriteIds = prefs.getStringList('favorite_exercises') ?? [];
    _isLoading = false;
    notifyListeners();
  }

  Future<void> toggleFavorite(String exerciseId) async {
    final prefs = await SharedPreferences.getInstance();
    if (_favoriteIds.contains(exerciseId)) {
      _favoriteIds.remove(exerciseId);
    } else {
      _favoriteIds.add(exerciseId);
    }
    await prefs.setStringList('favorite_exercises', _favoriteIds);
    notifyListeners();
  }

  bool isFavorite(String exerciseId) {
    return _favoriteIds.contains(exerciseId);
  }
}
