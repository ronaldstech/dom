import 'package:isar/isar.dart';

part 'product_model.g.dart';

@collection
class Product {
  // Isar needs an auto-incrementing int id for its internal indexing
  Id localId = Isar.autoIncrement;

  // The true unique ID shared between Flutter and your online MySQL database
  @Index(unique: true, replace: true)
  final String id;

  final String name;
  final double price;
  final int stock;

  @Index()
  final DateTime updatedAt;

  // Sync state tracking flags
  @Index()
  final bool isSynced;

  @Index()
  final bool isDeleted;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    required this.updatedAt,
    this.isSynced = false,
    this.isDeleted = false,
  });

  // Helper method to copy the object with updated synchronization attributes
  Product copyWith({
    String? id,
    String? name,
    double? price,
    int? stock,
    DateTime? updatedAt,
    bool? isSynced,
    bool? isDeleted,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
      isDeleted: isDeleted ?? this.isDeleted,
    )..localId = localId;
  }

  // Convert local data to a Map format for your backend MySQL REST API
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'stock': stock,
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
