
import 'package:flutter/material.dart';

class Product {
  final int id;
  final String name;
  final String category;
  final String description;
  final int price;
  final int stock;
  final String? image;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.stock,
    this.image,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: int.tryParse('${json['id']}') ?? 0,
      name: json['name']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: json['price'] is num
          ? (json['price'] as num).toInt()
          : int.tryParse('${json['price']}') ?? 0,
      stock: json['stock'] is num
          ? (json['stock'] as num).toInt()
          : int.tryParse('${json['stock']}') ?? 0,
      image: json['image']?.toString(),
    );
  }

  IconData get icon {
    final value = category.toLowerCase();

    if (value.contains('protein')) return Icons.fitness_center;
    if (value.contains('shake') || value.contains('nutrisi')) {
      return Icons.local_drink;
    }
    if (value.contains('tea') || value.contains('minuman')) {
      return Icons.emoji_food_beverage;
    }
    if (value.contains('aloe') || value.contains('drink')) {
      return Icons.water_drop;
    }
    if (value.contains('snack')) return Icons.bakery_dining;

    return Icons.shopping_bag;
  }
}
