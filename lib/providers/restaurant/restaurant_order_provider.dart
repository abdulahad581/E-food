import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../models/restaurant/order_model.dart';
import '../../models/food_item.dart';
import '../../services/firestore_service.dart';

final restaurantOrderProvider = StateNotifierProvider<RestaurantOrderNotifier, List<OrderModel>>((ref) {
  return RestaurantOrderNotifier();
});

class RestaurantOrderNotifier extends StateNotifier<List<OrderModel>> {
  String? _restaurantId;

  RestaurantOrderNotifier() : super([]);

  void loadOrders(String restaurantId) {
    _restaurantId = restaurantId;
    RTDBService.streamRestaurantOrders(restaurantId).listen((event) {
      if (event.snapshot.value != null) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        final orders = data.entries.map((entry) {
          final value = Map<String, dynamic>.from(entry.value);
          return OrderModel(
            orderId: entry.key,
            userId: value['userId'] ?? '',
            restaurantId: value['restaurantId'] ?? '',
            customerName: value['customerName'] ?? '',
            itemsList: (value['items'] as List<dynamic>? ?? [])
                .map((item) => FoodItem.fromMap(item))
                .toList(),
            totalBill: (value['total'] ?? 0.0).toDouble(),
            orderStatus: value['status'] ?? 'pending',
            paymentStatus: value['paymentStatus'] ?? 'pending',
            createdAt: value['createdAt'] ?? DateTime.now().toIso8601String(), deliveryAddress: '',
          );
        }).toList();
        state = orders;
      } else {
        state = [];
      }
    });
  }

  Future<void> acceptOrder(String orderId) async {
    await RTDBService.updateOrder(orderId, {'status': 'preparing'});
  }

  Future<void> markAsReady(String orderId) async {
    await RTDBService.updateOrder(orderId, {'status': 'ready'});
  }
}