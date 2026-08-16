import '../food_item.dart';

class OrderModel {
  final String orderId;
  final String userId;
  final String restaurantId;
  final String customerName;
  final String deliveryAddress;
  final String? riderId;
  final String? riderName;
  final List<FoodItem> itemsList;
  final double totalBill;
  final String orderStatus;
  final String paymentStatus;
  final String createdAt;

  const OrderModel({
    required this.orderId,
    required this.userId,
    required this.restaurantId,
    required this.customerName,
    required this.deliveryAddress,
    this.riderId,
    this.riderName,
    required this.itemsList,
    required this.totalBill,
    required this.orderStatus,
    this.paymentStatus = 'pending',
    required this.createdAt,
  });

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      orderId: map['orderId'] ?? '',
      userId: map['userId'] ?? '',
      restaurantId: map['restaurantId'] ?? '',
      customerName: map['customerName'] ?? '',
      deliveryAddress: map['deliveryAddress'] ?? 'No Address Provided',
      riderId: map['riderId'],
      riderName: map['riderName'],
      itemsList: (map['items'] as List<dynamic>?)
          ?.map((item) => FoodItem.fromMap(Map<String, dynamic>.from(item)))
          .toList() ??
          [],
      totalBill: (map['total'] ?? 0.0).toDouble(),
      orderStatus: map['status'] ?? 'pending',
      paymentStatus: map['paymentStatus'] ?? 'pending',
      createdAt: map['createdAt'] ?? DateTime.now().toIso8601String(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'userId': userId,
      'restaurantId': restaurantId,
      'customerName': customerName,
      'deliveryAddress': deliveryAddress,
      'riderId': riderId,
      'riderName': riderName,
      'items': itemsList.map((item) => item.toMap()).toList(),
      'total': totalBill,
      'status': orderStatus,
      'paymentStatus': paymentStatus,
      'createdAt': createdAt,
    };
  }

  OrderModel copyWith({
    String? orderId,
    String? userId,
    String? restaurantId,
    String? customerName,
    String? deliveryAddress,
    String? riderId,
    String? riderName,
    List<FoodItem>? itemsList,
    double? totalBill,
    String? orderStatus,
    String? paymentStatus,
    String? createdAt,
  }) {
    return OrderModel(
      orderId: orderId ?? this.orderId,
      userId: userId ?? this.userId,
      restaurantId: restaurantId ?? this.restaurantId,
      customerName: customerName ?? this.customerName,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      riderId: riderId ?? this.riderId,
      riderName: riderName ?? this.riderName,
      itemsList: itemsList ?? this.itemsList,
      totalBill: totalBill ?? this.totalBill,
      orderStatus: orderStatus ?? this.orderStatus,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}