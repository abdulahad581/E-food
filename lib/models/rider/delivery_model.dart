class DeliveryModel {
  final String deliveryId;
  final String orderId;
  final String riderId;
  final String restaurantName;
  final String restaurantAddress; // 📍 Added: Restaurant text location
  final String customerName;
  final String customerAddress;   // 📍 Added: Customer text location
  final double restaurantLat;
  final double restaurantLng;
  final double customerLat;
  final double customerLng;
  double riderLat;
  double riderLng;
  String status;
  final String createdAt;
  String? updatedAt;

  DeliveryModel({
    required this.deliveryId,
    required this.orderId,
    required this.riderId,
    required this.restaurantName,
    this.restaurantAddress = '', // Default empty string
    required this.customerName,
    this.customerAddress = '',   // Default empty string
    required this.restaurantLat,
    required this.restaurantLng,
    required this.customerLat,
    required this.customerLng,
    this.riderLat = 0.0,
    this.riderLng = 0.0,
    this.status = 'available',
    required this.createdAt,
    this.updatedAt,
  });

  factory DeliveryModel.fromMap(Map<String, dynamic> map) {
    return DeliveryModel(
      deliveryId: map['deliveryId'] ?? '',
      orderId: map['orderId'] ?? '',
      riderId: map['riderId'] ?? '',
      restaurantName: map['restaurantName'] ?? '',
      // 🛠️ Reading Address Text from Firebase / RTDB
      restaurantAddress: map['restaurantAddress'] ?? map['restaurantLocation'] ?? '',
      customerName: map['customerName'] ?? '',
      customerAddress: map['customerAddress'] ?? map['deliveryAddress'] ?? map['address'] ?? '',

      restaurantLat: (map['restaurantLat'] ?? 0.0).toDouble(),
      restaurantLng: (map['restaurantLng'] ?? 0.0).toDouble(),
      customerLat: (map['customerLat'] ?? 0.0).toDouble(),
      customerLng: (map['customerLng'] ?? 0.0).toDouble(),
      riderLat: (map['riderLat'] ?? 0.0).toDouble(),
      riderLng: (map['riderLng'] ?? 0.0).toDouble(),
      status: map['status'] ?? 'available',
      createdAt: map['createdAt'] ?? DateTime.now().toIso8601String(),
      updatedAt: map['updatedAt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'deliveryId': deliveryId,
      'orderId': orderId,
      'riderId': riderId,
      'restaurantName': restaurantName,
      'restaurantAddress': restaurantAddress,
      'customerName': customerName,
      'customerAddress': customerAddress,
      'restaurantLat': restaurantLat,
      'restaurantLng': restaurantLng,
      'customerLat': customerLat,
      'customerLng': customerLng,
      'riderLat': riderLat,
      'riderLng': riderLng,
      'status': status,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  DeliveryModel copyWith({
    String? deliveryId,
    String? orderId,
    String? riderId,
    String? restaurantName,
    String? restaurantAddress,
    String? customerName,
    String? customerAddress,
    double? restaurantLat,
    double? restaurantLng,
    double? customerLat,
    double? customerLng,
    double? riderLat,
    double? riderLng,
    String? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return DeliveryModel(
      deliveryId: deliveryId ?? this.deliveryId,
      orderId: orderId ?? this.orderId,
      riderId: riderId ?? this.riderId,
      restaurantName: restaurantName ?? this.restaurantName,
      restaurantAddress: restaurantAddress ?? this.restaurantAddress,
      customerName: customerName ?? this.customerName,
      customerAddress: customerAddress ?? this.customerAddress,
      restaurantLat: restaurantLat ?? this.restaurantLat,
      restaurantLng: restaurantLng ?? this.restaurantLng,
      customerLat: customerLat ?? this.customerLat,
      customerLng: customerLng ?? this.customerLng,
      riderLat: riderLat ?? this.riderLat,
      riderLng: riderLng ?? this.riderLng,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}