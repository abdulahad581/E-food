import 'package:equatable/equatable.dart';

class FoodItem extends Equatable {
  final String id;
  final String name;
  final double price;
  final String category;
  final String imageUrl;
  final String description; // 🟢 Added Description
  final String restaurantAddress; // 🟢 Added Location / Address
  final bool isAvailable;
  final List<String>? variations; // FUTURE-PROOF: Extensible customization mapping

  const FoodItem({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.imageUrl,
    this.description = '', // Default empty string
    this.restaurantAddress = '', // Default empty string
    this.isAvailable = true,
    this.variations,
  });

  factory FoodItem.fromMap(Map<String, dynamic> map) {
    return FoodItem(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      category: map['category'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      description: map['description'] ?? '', // 🟢 Map se read karein
      restaurantAddress: map['restaurantAddress'] ?? '', // 🟢 Map se read karein
      isAvailable: map['isAvailable'] ?? true,
      variations: map['variations'] != null
          ? List<String>.from(map['variations'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'category': category,
      'imageUrl': imageUrl,
      'description': description, // 🟢 Map mein save karein
      'restaurantAddress': restaurantAddress, // 🟢 Map mein save karein
      'isAvailable': isAvailable,
      'variations': variations,
    };
  }

  FoodItem copyWith({
    String? id,
    String? name,
    double? price,
    String? category,
    String? imageUrl,
    String? description, // 🟢 Added to copyWith
    String? restaurantAddress, // 🟢 Added to copyWith
    bool? isAvailable,
    List<String>? variations,
  }) {
    return FoodItem(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      description: description ?? this.description,
      restaurantAddress: restaurantAddress ?? this.restaurantAddress,
      isAvailable: isAvailable ?? this.isAvailable,
      variations: variations ?? this.variations,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    price,
    category,
    imageUrl,
    description, // 🟢 Included in Equatable props
    restaurantAddress, // 🟢 Included in Equatable props
    isAvailable,
    variations,
  ];
}