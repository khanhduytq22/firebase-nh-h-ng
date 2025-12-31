import 'package:cloud_firestore/cloud_firestore.dart';
class MenuItem {
  final String id;
  final String name;
  final String description;
  final String category;
  final double price;
  final List<String> ingredients;
  final bool isVegetarian;
  final bool isSpicy;
  final bool isAvailable;

  MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.ingredients,
    required this.isVegetarian,
    required this.isSpicy,
    required this.isAvailable,
  });

  factory MenuItem.fromMap(Map<String, dynamic> data, String documentId) {
    return MenuItem(
      id: documentId,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      ingredients: List<String>.from(data['ingredients'] ?? []),
      isVegetarian: data['isVegetarian'] ?? false,
      isSpicy: data['isSpicy'] ?? false,
      isAvailable: data['isAvailable'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'category': category,
      'price': price,
      'ingredients': ingredients,
      'isVegetarian': isVegetarian,
      'isSpicy': isSpicy,
      'isAvailable': isAvailable,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}