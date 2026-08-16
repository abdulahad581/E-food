import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../models/rider/delivery_model.dart';
import '../../../providers/rider/rider_order_provider.dart';
import '../../../screens/rider/navigation_track_screen.dart';

class AvailableJobsTab extends ConsumerStatefulWidget {
  const AvailableJobsTab({super.key});

  @override
  ConsumerState<AvailableJobsTab> createState() => _AvailableJobsTabState();
}

class _AvailableJobsTabState extends ConsumerState<AvailableJobsTab> {
  @override
  void initState() {
    super.initState();
    // 🟢 Sirf Screen load hone par ek baar data load karega
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(riderOrderProvider.notifier).loadAvailableDeliveries();
    });
  }

  @override
  Widget build(BuildContext context) {
    final deliveries = ref.watch(riderOrderProvider);
    final riderNotifier = ref.read(riderOrderProvider.notifier);

    // 🟢 Pending, Ready aur Available teeno statuses wale orders rider ko dikhenge
    final availableJobs = deliveries.where((d) =>
    d.status == 'available' || d.status == 'pending' || d.status == 'ready'
    ).toList();

    return availableJobs.isEmpty
        ? const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 60,
            color: Color(0xFF2ECC71),
          ),
          SizedBox(height: 16),
          Text(
            'No available jobs right now 🚴‍♂️',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    )
        : ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: availableJobs.length,
      itemBuilder: (context, index) {
        final job = availableJobs[index];
        final payout = _calculatePayout(job).toStringAsFixed(2);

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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      job.restaurantName.isNotEmpty
                          ? job.restaurantName
                          : 'Restaurant Order',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF222222),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2ECC71).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '\$$payout',
                      style: const TextStyle(
                        color: Color(0xFF2ECC71),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.person_outline, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    'Customer: ${job.customerName}',
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.store, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    'Pickup: ${job.restaurantLat.toStringAsFixed(2)}, ${job.restaurantLng.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    'Delivery: ${job.customerLat.toStringAsFixed(2)}, ${job.customerLng.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final riderId = FirebaseAuth.instance.currentUser?.uid ?? 'rider_001';

                    // 🟢 Accept Delivery
                    await riderNotifier.acceptDelivery(job.deliveryId, riderId);

                    if (context.mounted) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => NavigationTrackScreen(
                            deliveryId: job.deliveryId,
                            restaurantName: job.restaurantName,
                            customerName: job.customerName,
                            deliveryAddress: '${job.customerLat}, ${job.customerLng}',
                          ),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE21B70),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Accept Delivery',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  double _calculatePayout(DeliveryModel job) {
    final distance = _calculateDistance(
      job.restaurantLat, job.restaurantLng,
      job.customerLat, job.customerLng,
    );
    return 5.0 + (distance * 0.5);
  }

  double _calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    const R = 6371; // Earth radius in km
    final dLat = (lat2 - lat1) * pi / 180;
    final dLng = (lng2 - lng1) * pi / 180;
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1 * pi / 180) * cos(lat2 * pi / 180) *
            sin(dLng / 2) * sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }
}