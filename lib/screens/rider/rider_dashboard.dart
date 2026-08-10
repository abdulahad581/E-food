import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../providers/customer/user_provider.dart';
import '../../providers/customer/cart_provider.dart';
import '../../providers/rider/rider_order_provider.dart';
import 'tabs/available_jobs_tab.dart';
import 'tabs/rider_profile_tab.dart';

class RiderDashboard extends ConsumerStatefulWidget {
  const RiderDashboard({super.key});

  @override
  ConsumerState<RiderDashboard> createState() => _RiderDashboardState();
}

class _RiderDashboardState extends ConsumerState<RiderDashboard> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // ✅ Load available deliveries for rider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(riderOrderProvider.notifier).loadAvailableDeliveries();
    });
  }

  // 🗺️ Customer ki location par Google Maps Navigation kholne ke liye
  Future<void> _openGoogleMaps(double lat, double lng) async {
    if (lat == 0.0 && lng == 0.0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid location coordinates')),
      );
      return;
    }

    final googleMapsUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    if (await canLaunchUrl(googleMapsUrl)) {
      await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open Google Maps')),
        );
      }
    }
  }

  // 💰 Delivery Complete karke Paise Admin Ledger mein transfer karne ke liye
  Future<void> _completeDelivery(String orderKey, double totalAmount) async {
    final dbRef = FirebaseDatabase.instance.ref();

    try {
      // 1. Order aur Delivery Status complete karein
      await dbRef.child('deliveries/$orderKey').update({'status': 'completed'});
      await dbRef.child('orders/$orderKey').update({'orderStatus': 'delivered'});

      // 2. 💸 Money Transaction: Admin Earnings increment karein
      final adminEarningsRef = dbRef.child('admin/dashboard/totalEarnings');
      await adminEarningsRef.runTransaction((mutableData) {
        double currentTotal = (mutableData as num?)?.toDouble() ?? 0.0;
        return Transaction.success(currentTotal + totalAmount);
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Delivery completed! Money sent to Admin ledger.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error completing delivery: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'E-Foodie Rider 🏍️',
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
            onPressed: () => _handleLogout(context, ref),
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          // 📍 TAB 1: Available & Active Delivery Jobs with Live Stream
          _buildAvailableJobsWithNavigation(),

          // 👤 TAB 2: Rider Profile
          const RiderProfileTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        selectedItemColor: const Color(0xFFE21B70),
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.work_outline),
            label: 'Available Jobs',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // 📦 Stream Widget: Live Location Orders Displaying (Fixed Parsing Logic)
  Widget _buildAvailableJobsWithNavigation() {
    return StreamBuilder(
      stream: FirebaseDatabase.instance.ref('deliveries').onValue,
      builder: (context, AsyncSnapshot<DatabaseEvent> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (!snapshot.hasData || snapshot.data?.snapshot.value == null) {
          return const Center(child: Text('No active delivery requests right now'));
        }

        List<Map<String, dynamic>> deliveries = [];

        try {
          final rawData = snapshot.data!.snapshot.value;

          if (rawData is Map) {
            rawData.forEach((key, value) {
              if (value is Map) {
                final Map<String, dynamic> delivery = Map<String, dynamic>.from(value);
                // Node key save kar rahe hain taake update operations mein help mile
                delivery['nodeKey'] = key.toString();

                // Sirf non-completed orders filter kar rahe hain
                if (delivery['status'] != 'completed') {
                  deliveries.add(delivery);
                }
              }
            });
          }
        } catch (e) {
          debugPrint('❌ Data parsing error: $e');
        }

        if (deliveries.isEmpty) {
          return const Center(child: Text('No active delivery requests right now'));
        }

        return ListView.builder(
          itemCount: deliveries.length,
          padding: const EdgeInsets.all(16),
          itemBuilder: (context, index) {
            final delivery = deliveries[index];
            final String orderKey = delivery['nodeKey'] ?? delivery['orderId'] ?? '';
            final String displayOrderId = delivery['orderId']?.toString() ?? orderKey;

            final double customerLat = (delivery['customerLat'] as num?)?.toDouble() ?? 0.0;
            final double customerLng = (delivery['customerLng'] as num?)?.toDouble() ?? 0.0;
            final double totalAmount = (delivery['totalAmount'] as num?)?.toDouble() ?? 0.0;
            final String customerAddress = delivery['customerAddress']?.toString() ?? 'Address not found';

            return Card(
              elevation: 3,
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Order #${displayOrderId.length > 8 ? displayOrderId.substring(0, 8) : displayOrderId}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(
                          '\$${totalAmount.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFE21B70),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const Divider(),

                    // 🏪 Restaurant
                    Text(
                      'From: ${delivery['restaurantName'] ?? 'Restaurant'}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),

                    // 🏠 Customer Shared Location & Address
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.location_on, color: Colors.green, size: 20),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'To: ${delivery['customerName'] ?? 'Customer'}\n$customerAddress',
                            style: TextStyle(color: Colors.grey[800], fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 🛠️ Navigation & Completion Action Buttons
                    Row(
                      children: [
                        // 🗺️ Google Maps Button
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _openGoogleMaps(customerLat, customerLng),
                            icon: const Icon(Icons.navigation, size: 18),
                            label: const Text('Navigate'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // 🏁 Complete Order Button
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _completeDelivery(orderKey, totalAmount),
                            icon: const Icon(Icons.check_circle, size: 18),
                            label: const Text('Complete'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2ECC71),
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _handleLogout(BuildContext context, WidgetRef ref) async {
    try {
      await FirebaseAuth.instance.signOut();
      ref.read(userProvider.notifier).resetUser();
      ref.read(cartProvider.notifier).clearCart();
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/login');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Logout failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}