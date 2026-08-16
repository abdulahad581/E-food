import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart'; // 👈 Added Firebase RTDB Direct Entry
import '../../models/customer/cart_item.dart';
import '../../providers/customer/cart_provider.dart';
import '../../providers/customer/user_provider.dart';
import '../../services/firestore_service.dart';
import 'order_tracking_screen.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  @override
  Widget build(BuildContext context) {
    final cartItems = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);
    final grandTotal = cartNotifier.grandTotal;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Your Cart',
          style: TextStyle(
            color: Color(0xFF222222),
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: const Color(0xFF222222),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: cartItems.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 80,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'Your cart is empty',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Add some delicious items! 🍕',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      )
          : Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: cartItems.length,
              itemBuilder: (context, index) {
                final cartItem = cartItems[index];
                return _CartItemCard(
                  cartItem: cartItem,
                  onIncrement: () {
                    cartNotifier.addToCart(cartItem.foodItem);
                  },
                  onDecrement: () {
                    cartNotifier.decrementQuantity(cartItem.foodItem.id);
                  },
                  onRemove: () {
                    cartNotifier.removeFromCart(cartItem.foodItem.id);
                  },
                );
              },
            ),
          ),
          _buildCheckoutBottomSheet(context, grandTotal),
        ],
      ),
    );
  }

  Widget _buildCheckoutBottomSheet(BuildContext context, double total) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Grand Total',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              Text(
                '\$${total.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF222222),
                ),
              ),
            ],
          ),
          ElevatedButton(
            onPressed: total > 0 ? () => _processCheckout(context, total) : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE21B70),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: const Text(
              'Place Order',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _processCheckout(BuildContext context, double total) async {
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Color(0xFFE21B70)),
            SizedBox(height: 16),
            Text('Processing Order...'),
          ],
        ),
      ),
    );

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('User not logged in');
      }

      final cartItems = ref.read(cartProvider);
      final userProfile = ref.read(userProvider);
      final orderId = 'order_${DateTime.now().millisecondsSinceEpoch}';

      // 1️⃣ Customer Order Object
      final orderData = {
        'orderId': orderId,
        'userId': user.uid,
        'userEmail': userProfile.email,
        'userName': userProfile.name,
        'customerName': userProfile.name,
        'items': cartItems.map((item) => item.foodItem.toMap()).toList(),
        'total': total,
        'status': 'available', // 🟢 Rider ke liye status 'available' set kia
        'paymentStatus': 'pending',
        'createdAt': DateTime.now().toIso8601String(),
      };

      // ✅ 1. Orders Node Mein Save Karein
      await RTDBService.createOrder(orderId, orderData);

      // 🟢 2. DELIVERIES NODE MEIN SAVING (Is se Rider Ko Order Dikhayega)
      final deliveryData = {
        'deliveryId': orderId,
        'orderId': orderId,
        'restaurantName': 'Main Restaurant', // Restaurant Name
        'customerName': userProfile.name.isNotEmpty ? userProfile.name : 'Customer',
        'restaurantLat': 34.1986, // Restaurant Coordinates
        'restaurantLng': 72.0404,
        'customerLat': 34.1920,   // Customer Coordinates
        'customerLng': 72.0200,
        'status': 'available',    // Status MUST be 'available'
        'createdAt': DateTime.now().toIso8601String(),
      };

      await FirebaseDatabase.instance
          .ref('deliveries/$orderId')
          .set(deliveryData);

      // ✅ Clear cart
      ref.read(cartProvider.notifier).clearCart();

      if (!mounted) return;
      Navigator.pop(context); // Close dialog

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order placed successfully! 🎉'),
          backgroundColor: Color(0xFF2ECC71),
          duration: Duration(seconds: 2),
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const OrderTrackingScreen(),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // Close dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Order Failed: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }
}

class _CartItemCard extends StatelessWidget {
  final CartItem cartItem;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  const _CartItemCard({
    required this.cartItem,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFFE21B70).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.restaurant,
              size: 30,
              color: const Color(0xFFE21B70).withOpacity(0.5),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cartItem.foodItem.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF222222),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${cartItem.totalItemPrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFFE21B70),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              GestureDetector(
                onTap: onDecrement,
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: cartItem.quantity > 1
                      ? const Color(0xFFE21B70)
                      : Colors.grey[300],
                  child: Icon(
                    Icons.remove,
                    size: 18,
                    color: cartItem.quantity > 1
                        ? Colors.white
                        : Colors.grey[600],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                cartItem.quantity.toString(),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF222222),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onIncrement,
                child: const CircleAvatar(
                  radius: 16,
                  backgroundColor: Color(0xFFE21B70),
                  child: Icon(
                    Icons.add,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onRemove,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.delete_outline,
                    size: 20,
                    color: Colors.red,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}