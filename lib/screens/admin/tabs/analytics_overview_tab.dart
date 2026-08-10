import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../../providers/admin/admin_dashboard_provider.dart';
import '../widgets/stats_card_widget.dart';

class AnalyticsOverviewTab extends ConsumerWidget {
  const AnalyticsOverviewTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(adminDashboardProvider);

    if (state.isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return StreamBuilder(
      // 📡 Firebase RTDB se Realtime Earnings Read karein
      stream: FirebaseDatabase.instance.ref('admin/dashboard/totalEarnings').onValue,
      builder: (context, AsyncSnapshot<DatabaseEvent> snapshot) {
        // Dynamic Live Total Sales from Firebase
        double liveTotalSales = state.totalSales;
        if (snapshot.hasData && snapshot.data?.snapshot.value != null) {
          liveTotalSales = (snapshot.data!.snapshot.value as num).toDouble();
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  // 💰 1. Total Sales (Live Updates from Rider Complete)
                  StatsCardWidget(
                    label: 'Total Sales',
                    value: '\$${liveTotalSales.toStringAsFixed(2)}',
                    color: const Color(0xFFE21B70),
                    icon: Icons.monetization_on,
                  ),

                  // 📊 2. Platform Commission (15% Cut)
                  StatsCardWidget(
                    label: 'Platform Commission (15%)',
                    value: '\$${(liveTotalSales * 0.15).toStringAsFixed(2)}',
                    color: const Color(0xFFF39C12),
                    icon: Icons.percent,
                  ),

                  // 📦 3. Active Orders
                  StatsCardWidget(
                    label: 'Active Orders',
                    value: state.activeOrders.toString(),
                    color: const Color(0xFF2ECC71),
                    icon: Icons.local_shipping,
                  ),

                  // 🏪 4. Registered Partners
                  StatsCardWidget(
                    label: 'Registered Partners',
                    value: state.totalPartners.toString(),
                    color: const Color(0xFF3498DB),
                    icon: Icons.business_center,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // 📋 Recent Activity Box
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Recent Activity',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF222222),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (state.orders.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'No recent orders',
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    else
                      ...state.orders.take(5).map((order) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: _getStatusColor(order.orderStatus),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Order #${order.orderId.substring(0, order.orderId.length > 6 ? 6 : order.orderId.length)} - ${order.customerName}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF222222),
                                ),
                              ),
                            ),
                            Text(
                              order.orderStatus.toUpperCase(),
                              style: TextStyle(
                                fontSize: 11,
                                color: _getStatusColor(order.orderStatus),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      )),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFFF39C12);
      case 'preparing':
        return const Color(0xFFE21B70);
      case 'en_route':
      case 'available':
      case 'on_the_way':
        return const Color(0xFF3498DB);
      case 'delivered':
      case 'completed':
        return const Color(0xFF2ECC71);
      default:
        return Colors.grey;
    }
  }
}