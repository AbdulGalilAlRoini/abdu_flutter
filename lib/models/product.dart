import 'package:abdu_market_vs/models/category.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String name;
  final double price;
  final String description;
  final String imageUrl;
  final Category category;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.imageUrl,
    required this.category,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final categoryValue = json['category'];
    final category = categoryValue is String
        ? _categoryFromString(categoryValue)
        : categoryValue is Map<String, dynamic>
            ? Category(
                id: categoryValue['id'].toString(),
                name: categoryValue['name'] as String,
              )
            : const Category(id: 'unknown', name: 'Unknown');

    final name = json['title'] as String? ?? json['name'] as String? ?? '';
    final imageUrl = json['thumbnail'] as String? ??
        json['image'] as String? ??
        json['imageUrl'] as String? ??
        '';

    return Product(
      id: json['id'].toString(),
      name: name,
      price: (json['price'] as num).toDouble(),
      description: json['description'] as String,
      imageUrl: imageUrl,
      category: category,
    );
  }

  factory Product.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final categoryValue = data['category'];
    final category = categoryValue is String
        ? _categoryFromString(categoryValue)
        : categoryValue is Map<String, dynamic>
            ? Category(
                id: categoryValue['id']?.toString() ?? 'unknown',
                name: categoryValue['name'] as String? ?? 'Unknown',
              )
            : const Category(id: 'unknown', name: 'Unknown');

    return Product(
      id: doc.id,
      name: data['name'] as String? ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      description: data['description'] as String? ?? '',
      imageUrl: data['imageUrl'] as String? ?? '',
      category: category,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'description': description,
      'imageUrl': imageUrl,
      'category': {
        'id': category.id,
        'name': category.name,
      },
    };
  }

  static Category _categoryFromString(String rawCategory) {
    final normalized = rawCategory.toLowerCase();
    if (normalized.contains('clothing')) {
      return const Category(id: 'clothes', name: 'Clothes');
    }
    if (normalized.contains('electronics')) {
      return const Category(id: 'electronics', name: 'Electronics');
    }
    if (normalized.contains('jewel')) {
      return const Category(id: 'jewelry', name: 'Jewelry');
    }
    return Category(
      id: normalized,
      name: rawCategory[0].toUpperCase() + rawCategory.substring(1),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'description': description,
      'imageUrl': imageUrl,
      'category': {
        'id': category.id,
        'name': category.name,
      },
    };
  }
}
