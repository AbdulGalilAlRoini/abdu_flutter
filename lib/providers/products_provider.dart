import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../models/product.dart';

class ProductsProvider extends ChangeNotifier {
  final List<Product> _products = [];
  bool _isLoading = false;
  String? _error;
  bool _isOffline = false;

  List<Product> get products => List.unmodifiable(_products);
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isOffline => _isOffline;

  Future<Directory> get _localDirectory async {
    return await getApplicationDocumentsDirectory();
  }

  Future<File> get _cacheFile async {
    final directory = await _localDirectory;
    return File('${directory.path}/cached_products.json');
  }

  Future<void> fetchProducts() async {
    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    _isOffline = false;
    notifyListeners();

    try {
      final response = await http.get(Uri.parse('https://dummyjson.com/products'));
      if (response.statusCode != 200) {
        await _loadFromCache(
          fallbackMessage: 'Failed to fetch products: ${response.statusCode}',
        );
      } else {
        final Map<String, dynamic> jsonBody = jsonDecode(response.body) as Map<String, dynamic>;
        final productsJson = jsonBody['products'] as List<dynamic>?;
        if (productsJson == null) {
          throw FormatException('Invalid response format');
        }

        _products.clear();
        _products.addAll(
          productsJson.map((item) => Product.fromJson(item as Map<String, dynamic>)),
        );
        await _saveCache(response.body);
      }
    } on SocketException catch (_) {
      await _loadFromCache(
        fallbackMessage: 'Offline: Unable to connect. Showing last saved data if available.',
      );
    } catch (e) {
      await _loadFromCache(fallbackMessage: e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveCache(String rawJson) async {
    try {
      final file = await _cacheFile;
      await file.writeAsString(rawJson);
    } catch (_) {
      // Ignore caching errors.
    }
  }

  Future<void> _loadFromCache({String? fallbackMessage}) async {
    try {
      final file = await _cacheFile;
      if (!await file.exists()) {
        _error = fallbackMessage ?? 'No cached products available.';
        return;
      }

      final contents = await file.readAsString();
      final decoded = jsonDecode(contents);
      final productsJson = decoded is Map<String, dynamic>
          ? decoded['products'] as List<dynamic>? ?? []
          : decoded is List<dynamic>
              ? decoded
              : <dynamic>[];

      if (productsJson.isEmpty) {
        _error = fallbackMessage ?? 'No cached products available.';
        return;
      }

      _products.clear();
      _products.addAll(
        productsJson.map((item) => Product.fromJson(item as Map<String, dynamic>)),
      );
      _isOffline = true;
    } catch (_) {
      _error = fallbackMessage ?? 'Unable to load cached products.';
    }
  }
}
