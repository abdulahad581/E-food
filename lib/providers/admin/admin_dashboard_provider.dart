import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../models/admin/admin_order_model.dart';
import '../../models/restaurant/restaurant_partner_model.dart';
import '../../models/admin/admin_model.dart';
import '../../services/firestore_service.dart';

final adminDashboardProvider = StateNotifierProvider<AdminNotifier, AdminState>((ref) {
  return AdminNotifier();
});

class AdminState {
  final List<AdminModel> admins;
  final AdminModel? currentAdmin;
  final List<AdminOrderModel> orders;
  final List<RestaurantPartner> restaurants;
  final double totalSales;
  final int activeOrders;
  final int totalPartners;
  final bool isLoading;
  final String? error;

  const AdminState({
    this.admins = const [],
    this.currentAdmin,
    this.orders = const [],
    this.restaurants = const [],
    this.totalSales = 0,
    this.activeOrders = 0,
    this.totalPartners = 0,
    this.isLoading = false,
    this.error,
  });

  AdminState copyWith({
    List<AdminModel>? admins,
    AdminModel? currentAdmin,
    List<AdminOrderModel>? orders,
    List<RestaurantPartner>? restaurants,
    double? totalSales,
    int? activeOrders,
    int? totalPartners,
    bool? isLoading,
    String? error,
  }) {
    return AdminState(
      admins: admins ?? this.admins,
      currentAdmin: currentAdmin ?? this.currentAdmin,
      orders: orders ?? this.orders,
      restaurants: restaurants ?? this.restaurants,
      totalSales: totalSales ?? this.totalSales,
      activeOrders: activeOrders ?? this.activeOrders,
      totalPartners: totalPartners ?? this.totalPartners,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AdminNotifier extends StateNotifier<AdminState> {
  AdminNotifier() : super(const AdminState()) {
    _loadRealTimeData();
  }

  void _loadRealTimeData() {
    // Restaurants
    RTDBService.streamRestaurants().listen((event) {
      if (event.snapshot.value != null) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        final restaurants = data.entries.map((entry) {
          final value = Map<String, dynamic>.from(entry.value);
          return RestaurantPartner(
            id: entry.key,
            name: value['name'] ?? '',
            email: value['email'] ?? '',
            phone: value['phone'] ?? '',
            isApproved: value['isApproved'] ?? false,
            address: value['address'],
            imageUrl: value['imageUrl'],
            lat: (value['lat'] as num?)?.toDouble(),
            lng: (value['lng'] as num?)?.toDouble(),
          );
        }).toList();
        state = state.copyWith(
          restaurants: restaurants,
          totalPartners: restaurants.length,
        );
      }
    });

    // Orders
    RTDBService.streamAllOrders().listen((event) {
      if (event.snapshot.value != null) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        final orders = data.entries.map((entry) {
          final value = Map<String, dynamic>.from(entry.value);
          return AdminOrderModel(
            orderId: entry.key,
            customerName: value['customerName'] ?? '',
            customerPhone: value['customerPhone'] ?? '',
            restaurantName: value['restaurantName'] ?? '',
            restaurantPhone: value['restaurantPhone'] ?? '',
            riderName: value['riderName'] ?? '',
            riderPhone: value['riderPhone'] ?? '',
            totalBill: (value['totalBill'] ?? value['total'] ?? 0.0).toDouble(),
            orderStatus: value['orderStatus'] ?? value['status'] ?? 'pending',
          );
        }).toList();

        final activeOrders = orders.where((o) => o.orderStatus != 'delivered').length;
        final totalSales = orders
            .where((o) => o.orderStatus == 'delivered')
            .fold(0.0, (sum, item) => sum + item.totalBill);

        state = state.copyWith(
          orders: orders,
          activeOrders: activeOrders,
          totalSales: totalSales,
        );
      }
    });
  }

  // ✅ ADD THIS METHOD
  Future<void> loadCurrentAdmin(String adminId) async {
    try {
      state = state.copyWith(isLoading: true);
      final snapshot = await RTDBService.getAdmin(adminId);
      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        state = state.copyWith(
          currentAdmin: AdminModel(
            id: adminId,
            name: data['name'] ?? '',
            email: data['email'] ?? '',
            phone: data['phone'] ?? '',
            permissions: List<String>.from(data['permissions'] ?? []),
            isActive: data['isActive'] ?? true,
            createdAt: data['createdAt'] ?? DateTime.now().toIso8601String(),
            lastLogin: data['lastLogin'],
          ),
          isLoading: false,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> toggleRestaurantApproval(String id) async {
    final index = state.restaurants.indexWhere((r) => r.id == id);
    if (index != -1) {
      final updatedStatus = !state.restaurants[index].isApproved;
      await RTDBService.updateRestaurant(id, {'isApproved': updatedStatus});
    }
  }

  Future<void> forceCompleteOrder(String orderId) async {
    await RTDBService.updateOrder(orderId, {'status': 'delivered'});
  }

  void initiateCall(String phoneNumber) {
    print('📞 Calling: $phoneNumber');
  }

  void openAdminChat(String entityId) {
    print('💬 Chat with: $entityId');
  }
}