import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';

import '../customer/login_screen.dart';

class RiderDashboard extends StatefulWidget {
  const RiderDashboard({super.key});

  @override
  State<RiderDashboard> createState() => _RiderDashboardState();
}

class _RiderDashboardState extends State<RiderDashboard> {
  // 🌐 Database Regional Instance URL
  static const String rtdbUrl =
      "https://e-fooodie-default-rtdb.asia-southeast1.firebasedatabase.app";

  String _selectedFilter = 'all'; // 'all', 'pending', 'delivering'


  Future<void> _logout(BuildContext context) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE21B70),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    // 🟢 Agar user 'Logout' par click kare:
    if (confirm == true) {
      // 1️⃣ Firebase se Sign Out karein
      await FirebaseAuth.instance.signOut();

      // 2️⃣ Black Screen se bachne ke liye safe context check aur clean navigation
      if (context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => const LoginScreen(),
          ),
              (route) => false, // 👈 Purani tamam screens clear kar dega
        );
      }
    }
  }
  // 👤 Rider Profile BottomSheet
  void _showProfileBottomSheet() {
    final user = FirebaseAuth.instance.currentUser;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 35,
                backgroundColor: Color(0xFFE21B70),
                child: Icon(Icons.two_wheeler, size: 40, color: Colors.white),
              ),
              const SizedBox(height: 12),
              Text(
                user?.displayName ?? 'Active Rider 🚴‍♂️',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                user?.email ?? 'rider@delivery.com',
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const Divider(height: 30),
              ListTile(
                leading: const Icon(Icons.history, color: Color(0xFFE21B70)),
                title: const Text('Delivery History'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text('Logout', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  _logout(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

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
      await dbRef
          .child('orders/$orderKey')
          .update({'orderStatus': 'delivered', 'status': 'completed'});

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

  // 📊 Top Header: Rider Stats Cards
  Widget _buildEarningHeader(List<Map<String, dynamic>> activeOrders) {
    double activeTotal = activeOrders.fold(
        0.0, (sum, item) => sum + ((item['totalAmount'] as num?)?.toDouble() ?? (item['total'] as num?)?.toDouble() ?? 0.0));

    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              'Active Requests',
              '${activeOrders.length}',
              Icons.pedal_bike,
              Colors.blue,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'Active Value',
              '\$${activeTotal.toStringAsFixed(2)}',
              Icons.account_balance_wallet,
              const Color(0xFF2ECC71),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: color.withOpacity(0.2),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 🏷️ Filter Chips Widget
  Widget _buildFilterChips() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _buildChip('All Jobs', 'all'),
          const SizedBox(width: 8),
          _buildChip('Pending', 'pending'),
          const SizedBox(width: 8),
          _buildChip('Delivering', 'delivering'),
        ],
      ),
    );
  }

  Widget _buildChip(String label, String filterKey) {
    final bool isSelected = _selectedFilter == filterKey;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      selectedColor: const Color(0xFFE21B70),
      backgroundColor: Colors.grey[200],
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _selectedFilter = filterKey;
          });
        }
      },
    );
  }

  // 📦 Main Live Data Stream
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
                CircularProgressIndicator(color: Color(0xFFE21B70)),
                SizedBox(height: 12),
                Text('Fetching active orders...'),
              ],
            ),
          );
        }

        List<Map<String, dynamic>> deliveries = [];

        try {
          final rootMap = snapshot.data?.snapshot.value;

          if (rootMap is Map) {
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

                  // Filter out finished orders
                  if (status != 'completed' && status != 'delivered') {
                    if (_selectedFilter == 'all') {
                      deliveries.add(delivery);
                    } else if (_selectedFilter == 'pending' &&
                        (status == 'pending' || status == 'available')) {
                      deliveries.add(delivery);
                    } else if (_selectedFilter == 'delivering' &&
                        (status == 'accepted' || status == 'on_the_way')) {
                      deliveries.add(delivery);
                    }
                  }
                }
              });
            }
          }
        } catch (e) {
          debugPrint('❌ Data parsing error: $e');
        }

        return Column(
          children: [
            // Top Earning/Status Header Cards
            _buildEarningHeader(deliveries),
            _buildFilterChips(),
            const Divider(height: 1),

            // Orders List
            Expanded(
              child: deliveries.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.pedal_bike,
                        size: 60, color: Colors.grey[400]),
                    const SizedBox(height: 12),
                    Text(
                      'No active delivery requests',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              )
                  : ListView.builder(
                itemCount: deliveries.length,
                padding: const EdgeInsets.all(16),
                itemBuilder: (context, index) {
                  final delivery = deliveries[index];
                  final String orderKey =
                      delivery['nodeKey'] ?? delivery['orderId'] ?? '';
                  final String displayOrderId =
                      delivery['orderId']?.toString() ?? orderKey;

                  final double customerLat =
                      (delivery['customerLat'] as num?)?.toDouble() ??
                          0.0;
                  final double customerLng =
                      (delivery['customerLng'] as num?)?.toDouble() ??
                          0.0;
                  final double totalAmount = (delivery['totalAmount'] as num?)?.toDouble() ??
                      (delivery['total'] as num?)?.toDouble() ??
                      0.0;
                  final String customerAddress =
                      delivery['customerAddress']?.toString() ??
                          delivery['deliveryAddress']?.toString() ??
                          delivery['address']?.toString() ??
                          'Address not found';

                  final String currentStatus = (delivery['status'] ??
                      delivery['orderStatus'] ??
                      'Pending')
                      .toString();

                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'Order #${displayOrderId.length > 8 ? displayOrderId.substring(0, 8) : displayOrderId}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE21B70)
                                          .withOpacity(0.1),
                                      borderRadius:
                                      BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      currentStatus.toUpperCase(),
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: Color(0xFFE21B70),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                '\$${totalAmount.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2ECC71),
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 20),

                          // 🏪 Restaurant Name
                          Row(
                            children: [
                              const Icon(Icons.storefront,
                                  color: Color(0xFFE21B70), size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'From: ${delivery['restaurantName'] ?? 'Main Restaurant'}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // 🏠 Customer Details
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.location_on,
                                  color: Colors.green, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'To: ${delivery['customerName'] ?? delivery['userName'] ?? 'Customer'}\n$customerAddress',
                                  style: TextStyle(
                                    color: Colors.grey[800],
                                    fontSize: 13,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // 🛠️ Action Buttons
                          Row(
                            children: [
                              // 🗺️ Navigation
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => _openGoogleMaps(
                                      customerLat, customerLng),
                                  icon: const Icon(Icons.navigation,
                                      size: 16),
                                  label: const Text('Navigate'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),

                              // 🏁 Complete Order
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => _completeDelivery(
                                      orderKey, totalAmount),
                                  icon: const Icon(Icons.check_circle,
                                      size: 16),
                                  label: const Text('Complete'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                    const Color(0xFF2ECC71),
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius.circular(8),
                                    ),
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
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.two_wheeler, color: Color(0xFFE21B70)),
            SizedBox(width: 8),
            Text(
              'Rider Dashboard',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF222222),
              ),
            ),
          ],
        ),
        actions: [
          // Rider Profile Icon
          IconButton(
            icon: const Icon(Icons.account_circle, color: Color(0xFF222222), size: 28),
            onPressed: _showProfileBottomSheet,
          ),
          // Logout Button
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: _buildAvailableJobsWithNavigation(),
    );
  }
}