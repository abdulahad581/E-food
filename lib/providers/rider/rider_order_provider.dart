import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../models/rider/delivery_model.dart';
import '../../services/firestore_service.dart';

final riderOrderProvider =
StateNotifierProvider<RiderOrderNotifier, List<DeliveryModel>>((ref) {
  return RiderOrderNotifier();
});

class RiderOrderNotifier extends StateNotifier<List<DeliveryModel>> {
  String? _riderId;

  RiderOrderNotifier() : super([]);

  // 🟢 1. Realtime Available Deliveries Stream
  void loadAvailableDeliveries() {
    RTDBService.streamAvailableDeliveries().listen((event) {
      if (event.snapshot.value != null) {
        try {
          final rawData = Map<dynamic, dynamic>.from(event.snapshot.value as Map);
          final List<DeliveryModel> loadedDeliveries = [];

          rawData.forEach((key, value) {
            if (value != null) {
              final mapValue = Map<String, dynamic>.from(value as Map);
              final delivery = DeliveryModel.fromMap({
                ...mapValue,
                'deliveryId': key.toString(),
              });

              // Sirf available / pending status wale orders add honge
              if (delivery.status == 'available' || delivery.status == 'pending') {
                loadedDeliveries.add(delivery);
              }
            }
          });

          state = loadedDeliveries;
        } catch (e) {
          print('❌ Error parsing available deliveries: $e');
          state = [];
        }
      } else {
        state = [];
      }
    });
  }

  // 🟢 2. Realtime Rider Specific Deliveries Stream
  void loadRiderDeliveries(String riderId) {
    _riderId = riderId;
    RTDBService.streamRiderDeliveries(riderId).listen((event) {
      if (event.snapshot.value != null) {
        try {
          final rawData = Map<dynamic, dynamic>.from(event.snapshot.value as Map);
          final List<DeliveryModel> loadedDeliveries = [];

          rawData.forEach((key, value) {
            if (value != null) {
              final mapValue = Map<String, dynamic>.from(value as Map);
              loadedDeliveries.add(
                DeliveryModel.fromMap({
                  ...mapValue,
                  'deliveryId': key.toString(),
                }),
              );
            }
          });

          state = loadedDeliveries;
        } catch (e) {
          print('❌ Error parsing rider deliveries: $e');
          state = [];
        }
      } else {
        state = [];
      }
    });
  }

  // 🟢 3. Actions
  Future<void> acceptDelivery(String deliveryId, String riderId) async {
    await RTDBService.updateDelivery(deliveryId, {
      'riderId': riderId,
      'status': 'accepted',
    });
  }

  Future<void> updateRiderLocation(
      String deliveryId, double lat, double lng) async {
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