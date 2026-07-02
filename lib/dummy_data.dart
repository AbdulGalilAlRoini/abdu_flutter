import 'package:cloud_firestore/cloud_firestore.dart';
import 'models/category.dart';
import 'models/product.dart';

final List<Category> categories = [
  Category(id: 'c1', name: 'Electronics'),
  Category(id: 'c2', name: 'Clothes'),
  Category(id: 'c3', name: 'Books'),
];

final List<Product> products = [
  Product(
    id: 'p1',
    name: 'Wireless Headphones',
    price: 79.99,
    description:
        'Comfortable over-ear headphones with noise cancellation and long battery life.',
    imageUrl:
        'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=800&q=80',
    category: categories[0], // Electronics
  ),
  Product(
    id: 'p2',
    name: 'Smartphone Stand',
    price: 19.99,
    description: 'Adjustable desktop stand for smartphones and small tablets.',
    imageUrl:
        'https://images.unsplash.com/photo-1586953208448-b95a79798f07?w=800&q=80',
    category: categories[0], // Electronics
  ),
  Product(
    id: 'p3',
    name: 'Bluetooth Speaker',
    price: 49.99,
    description:
        'Portable Bluetooth speaker with rich bass and splash-resistant design.',
    imageUrl:
        'https://images.unsplash.com/photo-1608043152269-423dbba4e7e1?w=800&q=80',
    category: categories[0], // Electronics
  ),
  Product(
    id: 'p4',
    name: 'Denim Jacket',
    price: 59.99,
    description:
        'Classic denim jacket with a modern slim fit and durable stitching.',
    imageUrl:
        'https://images.unsplash.com/photo-1576995853123-5a10305d93c0?w=800&q=80',
    category: categories[1], // Clothes
  ),
  Product(
    id: 'p5',
    name: 'Running Sneakers',
    price: 89.99,
    description:
        'Lightweight running sneakers designed for comfort and stability.',
    imageUrl:
        'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=800&q=80',
    category: categories[1], // Clothes
  ),
  Product(
    id: 'p6',
    name: 'Graphic T-Shirt',
    price: 24.99,
    description: 'Soft cotton tee with a bold graphic print and relaxed fit.',
    imageUrl:
        'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=800&q=80',
    category: categories[1], // Clothes
  ),
  Product(
    id: 'p7',
    name: 'Mystery Novel',
    price: 14.99,
    description:
        'A thrilling mystery novel full of twists, perfect for late-night reading.',
    imageUrl:
        'https://images.unsplash.com/photo-1544947950-fa07a98d237f?w=800&q=80',
    category: categories[2], // Books
  ),
  Product(
    id: 'p8',
    name: 'Self-Improvement Guide',
    price: 21.99,
    description:
        'A practical self-help book for building better habits and staying productive.',
    imageUrl:
        'https://images.unsplash.com/photo-1589829085413-56de8ae18c73?w=800&q=80',
    category: categories[2], // Books
  ),
  Product(
    id: 'p9',
    name: 'Cookbook Collection',
    price: 29.99,
    description:
        'A cookbook featuring easy recipes from around the world for home cooks.',
    imageUrl:
        'https://images.unsplash.com/photo-1556910103-1c02745aae4d?w=800&q=80',
    category: categories[2], // Books
  ),
  Product(
    id: 'p10',
    name: 'Wireless Charger',
    price: 34.99,
    description:
        'Fast wireless charger compatible with most Qi-enabled phones.',
    imageUrl:
        'https://images.unsplash.com/photo-1622445272461-c458020d18ce?w=800&q=80',
    category: categories[0], // Electronics
  ),
];

Future<void> uploadDummyDataToFirestore() async {
  final firestore = FirebaseFirestore.instance;
  final productsCollection = firestore.collection('products');
  final batch = firestore.batch();

  for (final product in products) {
    final docRef = productsCollection.doc(product.id);
    batch.set(docRef, product.toMap());
  }

  await batch.commit();
}
