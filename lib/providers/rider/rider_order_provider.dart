import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../models/rider/delivery_model.dart';
import '../../services/firestore_service.dart';

final riderOrderProvider = StateNotifierProvider<RiderOrderNotifier, List<DeliveryModel>>((ref) {
  return RiderOrderNotifier();
});

class RiderOrderNotifier extends StateNotifier<List<DeliveryModel>> {
  String? _riderId;

  RiderOrderNotifier() : super([]);

  void loadAvailableDeliveries() {
    RTDBService.streamAvailableDeliveries().listen((event) {
      if (event.snapshot.value != null) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        final deliveries = data.entries.map((entry) {
          final value = Map<String, dynamic>.from(entry.value);
          return DeliveryModel.fromMap({
            ...value,
            'deliveryId': entry.key,
          });
        }).toList();
        state = deliveries.where((d) => d.status == 'available').toList();
      } else {
        state = [];
      }
    });
  }

  void loadRiderDeliveries(String riderId) {
    _riderId = riderId;
    RTDBService.streamRiderDeliveries(riderId).listen((event) {
      if (event.snapshot.value != null) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        final deliveries = data.entries.map((entry) {
          final value = Map<String, dynamic>.from(entry.value);
          return DeliveryModel.fromMap({
            ...value,
            'deliveryId': entry.key,
          });
        }).toList();
        state = deliveries;
      } else {
        state = [];
      }
    });
  }

  Future<void> acceptDelivery(String deliveryId, String riderId) async {
    await RTDBService.updateDelivery(deliveryId, {
      'riderId': riderId,
      'status': 'accepted',
    });
  }

  Future<void> updateRiderLocation(String deliveryId, double lat, double lng) async {
    await RTDBService.updateDelivery(deliveryId, {
      'riderLat': lat,
      'riderLng': lng,
    });
  }

  Future<void> updateDeliveryStatus(String deliveryId, String status) async {
    await RTDBService.updateDelivery(deliveryId, {'status': status});
  }

  Future<void> completeDelivery(String deliveryId) async {
    await RTDBService.updateDelivery(deliveryId, {
      'status': 'delivered',
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }
}