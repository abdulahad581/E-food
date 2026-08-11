import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:url_launcher/url_launcher.dart';

class RiderDashboard extends StatefulWidget {
  const RiderDashboard({super.key});

  @override
  State<RiderDashboard> createState() => _RiderDashboardState();
}

class _RiderDashboardState extends State<RiderDashboard> {
  // 🌐 Database Regional Instance URL
  static const String rtdbUrl =
      "https://e-fooodie-default-rtdb.asia-southeast1.firebasedatabase.app";

  // 🗺️ Google Maps Navigation Function
  Future<void> _openGoogleMaps(double lat, double lng) async {
    if (lat == 0.0 || lng == 0.0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⚠️ Valid location coordinates not available'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    final Uri googleMapsUrl = Uri.parse('google.navigation:q=$lat,$lng&mode=d');
    final Uri webMapsUrl =
    Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');

    try {
      if (await canLaunchUrl(googleMapsUrl)) {
        await launchUrl(googleMapsUrl);
      } else if (await canLaunchUrl(webMapsUrl)) {
        await launchUrl(webMapsUrl, mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not launch maps';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error launching maps: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // 🏁 Complete Delivery Function
  Future<void> _completeDelivery(String orderKey, double totalAmount) async {
    final dbRef = FirebaseDatabase.instanceFor(
      app: Firebase.app(),
      databaseURL: rtdbUrl,
    ).ref();

    try {
      await dbRef.child('deliveries/$orderKey').update({'status': 'completed'});
      await dbRef.child('orders/$orderKey').update({'orderStatus': 'delivered', 'status': 'completed'});

      final adminEarningsRef = dbRef.child('admin/dashboard/totalEarnings');
      await adminEarningsRef.runTransaction((mutableData) {
        double currentTotal = (mutableData as num?)?.toDouble() ?? 0.0;
        return Transaction.success(currentTotal + totalAmount);
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Delivery marked as completed!'),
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

  // 📦 Stream Widget: Both 'orders' & 'deliveries' Node Supported
  Widget _buildAvailableJobsWithNavigation() {
    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseDatabase.instanceFor(
        app: Firebase.app(),
        databaseURL: rtdbUrl,
      ).ref().onValue,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error loading orders: ${snapshot.error}',
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 12),
                Text('Fetching active orders...'),
              ],
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data?.snapshot.value == null) {
          return const Center(
            child: Text(
              'No active delivery requests right now',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        List<Map<String, dynamic>> deliveries = [];

        try {
          final rootMap = snapshot.data!.snapshot.value;

          if (rootMap is Map) {
            // Check 'deliveries' or 'orders' node dynamically
            final ordersData = rootMap['deliveries'] ?? rootMap['orders'];

            if (ordersData is Map) {
              ordersData.forEach((key, value) {
                if (value is Map) {
                  final Map<String, dynamic> delivery =
                  Map<String, dynamic>.from(value);
                  delivery['nodeKey'] = key.toString();

                  final status = (delivery['status'] ??
                      delivery['orderStatus'] ??
                      'pending')
                      .toString()
                      .toLowerCase();

                  // Exclude completed or delivered orders
                  if (status != 'completed' && status != 'delivered') {
                    deliveries.add(delivery);
                  }
                }
              });
            }
          }
        } catch (e) {
          debugPrint('❌ Data parsing error: $e');
        }

        if (deliveries.isEmpty) {
          return const Center(
            child: Text(
              'No active delivery requests right now',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          itemCount: deliveries.length,
          padding: const EdgeInsets.all(16),
          itemBuilder: (context, index) {
            final delivery = deliveries[index];
            final String orderKey =
                delivery['nodeKey'] ?? delivery['orderId'] ?? '';
            final String displayOrderId =
                delivery['orderId']?.toString() ?? orderKey;

            final double customerLat =
                (delivery['customerLat'] as num?)?.toDouble() ?? 0.0;
            final double customerLng =
                (delivery['customerLng'] as num?)?.toDouble() ?? 0.0;
            final double totalAmount =
                (delivery['totalAmount'] as num?)?.toDouble() ?? 0.0;
            final String customerAddress =
                delivery['customerAddress']?.toString() ??
                    delivery['address']?.toString() ??
                    'Address not found';

            return Card(
              elevation: 3,
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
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
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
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

                    // 🏪 Restaurant Name
                    Text(
                      'From: ${delivery['restaurantName'] ?? 'Restaurant'}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),

                    // 🏠 Customer Location & Address
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.location_on,
                            color: Colors.green, size: 20),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'To: ${delivery['customerName'] ?? delivery['userName'] ?? 'Customer'}\n$customerAddress',
                            style: TextStyle(
                              color: Colors.grey[800],
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 🛠️ Action Buttons
                    Row(
                      children: [
                        // 🗺️ Google Maps Navigation
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                _openGoogleMaps(customerLat, customerLng),
                            icon: const Icon(Icons.navigation, size: 18),
                            label: const Text('Navigate'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // 🏁 Complete Order
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                _completeDelivery(orderKey, totalAmount),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Rider Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _buildAvailableJobsWithNavigation(),
    );
  }
}