import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/admin/admin_order_model.dart';
import '../../../providers/admin/admin_dashboard_provider.dart';

class AdminOrderCardWidget extends ConsumerWidget {
  final AdminOrderModel order;

  const AdminOrderCardWidget({super.key, required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adminNotifier = ref.read(adminDashboardProvider.notifier);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
          // 🔴 FIXED: Row Overflow Issue (Line 32 Fixed with Expanded)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Order #${order.orderId.length > 8 ? order.orderId.substring(0, 8) : order.orderId}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF222222),
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _getStatusColor(order.orderStatus).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  order.orderStatus.toUpperCase(),
                  style: TextStyle(
                    color: _getStatusColor(order.orderStatus),
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildInfoRow(Icons.person, 'Customer', order.customerName),
          _buildInfoRow(
              Icons.phone, 'Customer Phone', order.customerPhone ?? 'N/A'),
          _buildInfoRow(
              Icons.restaurant, 'Restaurant', order.restaurantName ?? 'N/A'),
          _buildInfoRow(
              Icons.phone, 'Restaurant Phone', order.restaurantPhone ?? 'N/A'),
          _buildInfoRow(Icons.motorcycle, 'Rider', order.riderName ?? 'N/A'),
          _buildInfoRow(
              Icons.phone, 'Rider Phone', order.riderPhone ?? 'N/A'),
          const SizedBox(height: 8),
          Text(
            'Total: \$${order.totalBill.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFFE21B70),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: order.orderStatus.toLowerCase() != 'delivered' &&
                  order.orderStatus.toLowerCase() != 'completed'
                  ? () =>
                  _showForceCompleteDialog(context, order, adminNotifier)
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE21B70),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Mark as Delivered',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🔴 FIXED: Info Row Overflow Safe Layout
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF222222),
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFFF39C12);
      case 'preparing':
        return const Color(0xFFE21B70);
      case 'en_route':
        return const Color(0xFF3498DB);
      case 'delivered':
      case 'completed':
        return const Color(0xFF2ECC71);
      default:
        return Colors.grey;
    }
  }

  void _showForceCompleteDialog(
      BuildContext context,
      AdminOrderModel order,
      dynamic adminNotifier,
      ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Force Complete Order'),
        content: const Text(
          'This will mark the order as delivered. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              adminNotifier.forceCompleteOrder(order.orderId);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Order marked as delivered!'),
                  backgroundColor: Color(0xFF2ECC71),
                ),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFE21B70),
            ),
            child: const Text('Complete'),
          ),
        ],
      ),
    );
  }
}