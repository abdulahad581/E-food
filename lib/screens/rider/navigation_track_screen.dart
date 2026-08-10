import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/firestore_service.dart';

class NavigationTrackScreen extends ConsumerStatefulWidget {
  final String deliveryId;
  final String restaurantName;
  final String customerName;
  final String deliveryAddress;

  const NavigationTrackScreen({
    super.key,
    required this.deliveryId,
    required this.restaurantName,
    required this.customerName,
    required this.deliveryAddress,
  });

  @override
  ConsumerState<NavigationTrackScreen> createState() => _NavigationTrackScreenState();
}

class _NavigationTrackScreenState extends ConsumerState<NavigationTrackScreen> {
  int _currentStep = 0;
  final List<String> _steps = [
    'Arrived at Store',
    'Pick Up Food',
    'Complete Delivery',
  ];
  double _riderLat = 0.0;
  double _riderLng = 0.0;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _listenToDelivery();
  }

  void _listenToDelivery() {
    if (_isListening) return;
    _isListening = true;

    // ✅ RTDB - Real-time delivery stream
    RTDBService.streamDelivery(widget.deliveryId).listen((event) {
      if (event.snapshot.value != null) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        if (mounted) {
          setState(() {
            _riderLat = (data['riderLat'] ?? 0.0).toDouble();
            _riderLng = (data['riderLng'] ?? 0.0).toDouble();
          });
        }
      }
    });
  }

  // ✅ Update rider location in RTDB
  Future<void> _updateRiderLocation() async {
    // 🔥 GEOLOCATOR BLUEPRINT:
    // final position = await Geolocator.getCurrentPosition();
    // final lat = position.latitude;
    // final lng = position.longitude;

    // Simulated location update
    final lat = 34.1986 + (0.001 * _currentStep);
    final lng = 72.0408 + (0.001 * _currentStep);

    await RTDBService.updateDelivery(widget.deliveryId, {
      'riderLat': lat,
      'riderLng': lng,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Delivery #${widget.deliveryId.substring(0, 8)}',
          style: const TextStyle(
            color: Color(0xFF222222),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: _steps.asMap().entries.map((entry) {
                return _buildStepIndicator(entry.key, entry.value);
              }).toList(),
            ),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: _buildMapLayout(),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 5,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              children: [
                _buildDeliveryInfo(),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _currentStep < 2 ? _updateStep : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE21B70),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          _currentStep == 2 ? 'Complete Delivery' : 'Update Status',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _updateStep() async {
    setState(() {
      _currentStep++;
    });

    await _updateRiderLocation();

    final statuses = ['picked_up', 'en_route', 'delivered'];
    await RTDBService.updateDelivery(widget.deliveryId, {
      'status': statuses[_currentStep - 1],
      'updatedAt': DateTime.now().toIso8601String(),
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${_steps[_currentStep - 1]} ✓'),
          backgroundColor: const Color(0xFF2ECC71),
        ),
      );
    }

    if (_currentStep == 3) {
      // ✅ Complete delivery
      await RTDBService.updateDelivery(widget.deliveryId, {
        'status': 'delivered',
        'updatedAt': DateTime.now().toIso8601String(),
      });

      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delivery Complete!'),
            content: const Text('Order has been successfully delivered.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
  }

  Widget _buildStepIndicator(int index, String label) {
    final isActive = index <= _currentStep;
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? const Color(0xFF2ECC71) : Colors.grey[300],
          ),
          child: Center(
            child: isActive
                ? const Icon(Icons.check, size: 18, color: Colors.white)
                : Text(
              (index + 1).toString(),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isActive ? const Color(0xFF222222) : Colors.grey,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildMapLayout() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.map,
          size: 100,
          color: Colors.grey,
        ),
        const SizedBox(height: 16),
        const Text(
          'Live Navigation Map',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF222222),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'GPS tracking and route optimization',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.gps_fixed,
              color: Color(0xFFE21B70),
            ),
            const SizedBox(width: 8),
            Text(
              'Rider Location: ${_riderLat.toStringAsFixed(4)}, ${_riderLng.toStringAsFixed(4)}',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDeliveryInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.restaurant, size: 20, color: Color(0xFFE21B70)),
              const SizedBox(width: 8),
              Text(
                widget.restaurantName,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF222222),
                ),
              ),
              const Spacer(),
              Text(
                _currentStep >= 1 ? '✓' : '⏳',
                style: TextStyle(
                  fontSize: 20,
                  color: _currentStep >= 1 ? const Color(0xFF2ECC71) : Colors.grey,
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            children: [
              const Icon(Icons.person, size: 20, color: Color(0xFFE21B70)),
              const SizedBox(width: 8),
              Text(
                'Deliver to: ${widget.customerName}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF222222),
                ),
              ),
              const Spacer(),
              Text(
                _currentStep >= 2 ? '✓' : '⏳',
                style: TextStyle(
                  fontSize: 20,
                  color: _currentStep >= 2 ? const Color(0xFF2ECC71) : Colors.grey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}