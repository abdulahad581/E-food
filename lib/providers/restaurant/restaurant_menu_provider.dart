import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../models/food_item.dart';
import '../../services/firestore_service.dart';

final restaurantMenuProvider = StateNotifierProvider<RestaurantMenuNotifier, List<FoodItem>>((ref) {
  return RestaurantMenuNotifier();
});

class RestaurantMenuNotifier extends StateNotifier<List<FoodItem>> {
  String? _restaurantId;

  RestaurantMenuNotifier() : super([]);

  void loadMenu(String restaurantId) {
    _restaurantId = restaurantId;
    print('📡 Loading menu for restaurant: $restaurantId');

    RTDBService.streamMenu(restaurantId).listen((event) {
      print('📡 Menu stream event received');

      if (event.snapshot.value != null) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        print('📡 Menu data: $data');

        final items = data.entries.map((entry) {
          final value = Map<String, dynamic>.from(entry.value);
          return FoodItem(
            id: entry.key,
            name: value['name'] ?? '',
            price: (value['price'] ?? 0.0).toDouble(),
            category: value['category'] ?? '',
            imageUrl: value['imageUrl'] ?? '',
            isAvailable: value['isAvailable'] ?? true,
            variations: value['variations'] != null
                ? List<String>.from(value['variations'])
                : null,
          );
        }).toList();

        print('✅ Menu items loaded: ${items.length}');
        state = items;
      } else {
        print('⚠️ No menu data found');
        state = [];
      }
    });
  }

  Future<void> addFoodItem(FoodItem item) async {
    if (_restaurantId == null) return;
    print('➕ Adding item: ${item.name}');
    await RTDBService.addMenuItem(_restaurantId!, item.id, item.toMap());
  }

  Future<void> deleteFoodItem(String id) async {
    if (_restaurantId == null) return;
    print('🗑️ Deleting item: $id');
    await RTDBService.deleteMenuItem(_restaurantId!, id);
  }

  Future<void> toggleAvailability(String id) async {
    final index = state.indexWhere((item) => item.id == id);
    if (index != -1) {
      final updatedItem = state[index].copyWith(
        isAvailable: !state[index].isAvailable,
      );
      state = [
        ...state.sublist(0, index),
        updatedItem,
        ...state.sublist(index + 1),
      ];
      if (_restaurantId != null) {
        await RTDBService.updateMenuItem(_restaurantId!, id, {'isAvailable': updatedItem.isAvailable});
      }
    }
  }
}