import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../models/customer/cart_item.dart';
import '../../models/food_item.dart';
import '../../services/firestore_service.dart';
// 🛠️ FIX: Correct RTDB Service Import

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});

class CartNotifier extends StateNotifier<List<CartItem>> {
  String? _userId;

  CartNotifier() : super([]);

  // 💰 Calculate Grand Total
  double get grandTotal {
    return state.fold(0.0, (sum, item) => sum + item.totalItemPrice);
  }

  // 🔄 Load Cart Items Stream
  void loadCart(String userId) {
    _userId = userId;
    RTDBService.streamCart(userId).listen((event) {
      if (event.snapshot.value != null) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        final items = data.entries.map((entry) {
          final value = Map<String, dynamic>.from(entry.value);
          return CartItem(
            foodItem: FoodItem.fromMap(value['foodItem']),
            quantity: value['quantity'] ?? 1,
          );
        }).toList();
        state = items;
      } else {
        state = [];
      }
    });
  }

  // ➕ Add Item to Cart
  Future<void> addToCart(FoodItem food) async {
    final existingIndex = state.indexWhere((item) => item.foodItem.id == food.id);
    if (existingIndex != -1) {
      final updatedItem = state[existingIndex].copyWith(
        quantity: state[existingIndex].quantity + 1,
      );
      state = [
        ...state.sublist(0, existingIndex),
        updatedItem,
        ...state.sublist(existingIndex + 1),
      ];
      if (_userId != null) {
        await RTDBService.addToCart(_userId!, food.id, {
          'foodItem': food.toMap(),
          'quantity': updatedItem.quantity,
        });
      }
    } else {
      final newItem = CartItem(foodItem: food);
      state = [...state, newItem];
      if (_userId != null) {
        await RTDBService.addToCart(_userId!, food.id, {
          'foodItem': food.toMap(),
          'quantity': 1,
        });
      }
    }
  }

  // ➖ Decrement Quantity
  void decrementQuantity(String foodId) {
    final existingIndex = state.indexWhere((item) => item.foodItem.id == foodId);
    if (existingIndex != -1) {
      final currentItem = state[existingIndex];
      if (currentItem.quantity > 1) {
        final updatedItem = currentItem.copyWith(quantity: currentItem.quantity - 1);
        state = [
          ...state.sublist(0, existingIndex),
          updatedItem,
          ...state.sublist(existingIndex + 1),
        ];
        if (_userId != null) {
          RTDBService.addToCart(_userId!, foodId, {
            'foodItem': currentItem.foodItem.toMap(),
            'quantity': updatedItem.quantity,
          });
        }
      } else {
        removeFromCart(foodId);
      }
    }
  }

  // 🗑️ Remove Single Item
  Future<void> removeFromCart(String foodId) async {
    state = state.where((item) => item.foodItem.id != foodId).toList();
    if (_userId != null) {
      await RTDBService.removeFromCart(_userId!, foodId);
    }
  }

  // 🧹 Clear Entire Cart
  Future<void> clearCart() async {
    state = [];
    if (_userId != null) {
      await RTDBService.clearCart(_userId!);
    }
  }

  // 🎯 NEW FEATURE: CHECKOUT WITH LOCATION & PAYMENT SENT TO RIDER
  Future<bool> checkoutAndPlaceOrder({
    required String restaurantId,
    required String restaurantName,
    required String customerName,
    required String customerAddress,
    required double customerLat,
    required double customerLng,
    required double restaurantLat,
    required double restaurantLng,
  }) async {
    if (state.isEmpty) return false;

    try {
      final dbRef = FirebaseDatabase.instance.ref();
      final String orderId = dbRef.child('orders').push().key ?? DateTime.now().millisecondsSinceEpoch.toString();
      final double totalPayment = grandTotal;

      // 📦 1. Order Object for Restaurant & Admin
      Map<String, dynamic> orderData = {
        'orderId': orderId,
        'userId': _userId ?? 'anonymous',
        'restaurantId': restaurantId,
        'restaurantName': restaurantName,
        'customerName': customerName,
        'customerAddress': customerAddress,
        'customerLat': customerLat,
        'customerLng': customerLng,
        'totalAmount': totalPayment,
        'paymentStatus': 'PAID', // ✅ Customer paid money
        'orderStatus': 'pending',
        'items': state.map((e) => {
          'name': e.foodItem.name,
          'price': e.foodItem.price,
          'quantity': e.quantity,
        }).toList(),
        'createdAt': DateTime.now().toIso8601String(),
      };

      // 🛵 2. Delivery Request for Rider (Contains Live Location & Amount)
      Map<String, dynamic> deliveryData = {
        'deliveryId': orderId,
        'orderId': orderId,
        'restaurantName': restaurantName,
        'customerName': customerName,
        'customerAddress': customerAddress,
        'restaurantLat': restaurantLat,
        'restaurantLng': restaurantLng,
        'customerLat': customerLat,
        'customerLng': customerLng,
        'totalAmount': totalPayment,
        'status': 'available', // Available for nearby riders
        'riderId': '',
        'createdAt': DateTime.now().toIso8601String(),
      };

      // 📡 Save to Firebase Database
      await dbRef.child('orders/$orderId').set(orderData);
      await dbRef.child('deliveries/$orderId').set(deliveryData);

      // 🧹 Clear cart after success
      await clearCart();
      return true;
    } catch (e) {
      print('❌ Error placing order: $e');
      return false;
    }
  }
}