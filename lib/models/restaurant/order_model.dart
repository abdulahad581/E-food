import '../food_item.dart';

class OrderModel {
  final String orderId;
  final String userId;
  final String restaurantId;
  final String customerName;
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
      itemsList: (map['items'] as List<dynamic>?)
          ?.map((item) => FoodItem.fromMap(item))
          .toList() ?? [],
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
      itemsList: itemsList ?? this.itemsList,
      totalBill: totalBill ?? this.totalBill,
      orderStatus: orderStatus ?? this.orderStatus,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}