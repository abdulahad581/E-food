import 'package:e_fooodie/screens/restaurant/widgets/add_item_form_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../providers/restaurant/restaurant_order_provider.dart';
import '../../providers/restaurant/restaurant_menu_provider.dart';
import '../../providers/customer/user_provider.dart';
import '../../providers/customer/cart_provider.dart';
import 'tabs/live_orders_tab.dart';
import 'tabs/manage_menu_tab.dart';

class RestaurantDashboard extends ConsumerStatefulWidget {
  const RestaurantDashboard({super.key});

  @override
  ConsumerState<RestaurantDashboard> createState() => _RestaurantDashboardState();
}

class _RestaurantDashboardState extends ConsumerState<RestaurantDashboard> {
  String? _restaurantId;

  @override
  void initState() {
    super.initState();
    _loadRestaurantData();
  }

  void _loadRestaurantData() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _restaurantId = user.uid; // Or use actual restaurant ID

      // ✅ Load orders
      ref.read(restaurantOrderProvider.notifier).loadOrders(_restaurantId!);

      // ✅ Load menu
      ref.read(restaurantMenuProvider.notifier).loadMenu(_restaurantId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            'E-Foodie Restaurant 👨‍🍳',
            style: TextStyle(
              color: Color(0xFF222222),
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              color: Colors.red,
              onPressed: () => _handleLogout(context),
            ),
          ],
          bottom: const TabBar(
            indicatorColor: const Color(0xFFE21B70),
            labelColor: const Color(0xFFE21B70),
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(
                icon: Icon(Icons.list_alt),
                text: 'Live Orders',
              ),
              Tab(
                icon: Icon(Icons.restaurant_menu),
                text: 'Manage Menu',
              ),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            LiveOrdersTab(),
            ManageMenuTab(),
          ],
        ),
      ),
    );
  }

  void _handleLogout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      ref.read(userProvider.notifier).resetUser();
      ref.read(cartProvider.notifier).clearCart();
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/login');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Logout failed: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}