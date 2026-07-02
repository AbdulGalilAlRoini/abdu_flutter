import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../models/product.dart';

class FavoritesProvider extends ChangeNotifier {
  final List<Product> _items = [];
  final Set<String> _favoriteIds = {};
  bool _isLoaded = false;

  FavoritesProvider() {
    _loadFavorites();
  }

  List<Product> get items => List.unmodifiable(_items);
  bool get isLoaded => _isLoaded;

  bool isFavorite(Product product) {
    return _favoriteIds.contains(product.id);
  }

  Future<Directory> get _localDirectory async {
    return await getApplicationDocumentsDirectory();
  }

  Future<File> get _favoritesFile async {
    final directory = await _localDirectory;
    return File('${directory.path}/favorites.json');
  }

  Future<void> _loadFavorites() async {
    try {
      final file = await _favoritesFile;
      if (!await file.exists()) {
        _isLoaded = true;
        notifyListeners();
        return;
      }

      final contents = await file.readAsString();
      final List<dynamic> jsonList = jsonDecode(contents) as List<dynamic>;
      _items.clear();
      _favoriteIds.clear();

      for (final rawItem in jsonList) {
        final product = Product.fromJson(rawItem as Map<String, dynamic>);
        _items.add(product);
        _favoriteIds.add(product.id);
      }
    } catch (_) {
      // If loading fails, keep the favorites list empty.
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  Future<void> _saveFavorites() async {
    try {
      final file = await _favoritesFile;
      final jsonList = _items.map((product) => product.toJson()).toList();
      await file.writeAsString(jsonEncode(jsonList));
    } catch (_) {
      // Ignore errors for now; persistence is best-effort.
    }
  }

  Future<void> addFavorite(Product product) async {
    if (!_favoriteIds.contains(product.id)) {
      _favoriteIds.add(product.id);
      _items.add(product);
      notifyListeners();
      await _saveFavorites();
    }
  }

  Future<void> removeFavorite(Product product) async {
    if (_favoriteIds.remove(product.id)) {
      _items.removeWhere((item) => item.id == product.id);
      notifyListeners();
      await _saveFavorites();
    }
  }
}
