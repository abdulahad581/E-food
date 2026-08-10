import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({super.key});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  // ✅ Map Controller
  final MapController _mapController = MapController();

  // ✅ Locations
  LatLng? _userLocation;
  LatLng? _riderLocation;
  LatLng? _restaurantLocation;

  // ✅ Order Status
  String _orderStatus = 'preparing'; // preparing, enroute, delivered
  bool _isLoading = true;

  // ✅ Fixed locations (demo ke liye)
  final LatLng _defaultLocation = const LatLng(24.8607, 67.0011); // Karachi

  @override
  void initState() {
    super.initState();
    _getUserLocation();
    _loadOrderData();
  }

  // ✅ User Location Get Karo
  Future<void> _getUserLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        await Geolocator.openLocationSettings();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _userLocation = _defaultLocation;
            _isLoading = false;
          });
          return;
        }
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _userLocation = LatLng(position.latitude, position.longitude);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _userLocation = _defaultLocation;
        _isLoading = false;
      });
    }
  }

  // ✅ Order Data Load Karo
  void _loadOrderData() {
    // ✅ Demo data - Database se replace karo
    _restaurantLocation = const LatLng(24.8557, 67.0011);
    _riderLocation = const LatLng(24.8587, 67.0031);
  }

  // ✅ Map Marker Build Karo
  List<Marker> _buildMarkers() {
    List<Marker> markers = [];

    // 🏠 User Location Marker
    if (_userLocation != null) {
      markers.add(
        Marker(
          width: 40,
          height: 40,
          point: _userLocation!,
          alignment: Alignment.center,
          child: const Icon(
            Icons.person_pin_circle,
            color: Colors.blue,
            size: 40,
          ),
        ),
      );
    }

    // 🏪 Restaurant Location Marker
    if (_restaurantLocation != null) {
      markers.add(
        Marker(
          width: 40,
          height: 40,
          point: _restaurantLocation!,
          alignment: Alignment.center,
          child: const Icon(
            Icons.restaurant,
            color: Colors.orange,
            size: 35,
          ),
        ),
      );
    }

    // 🛵 Rider Location Marker (agar order enroute hai)
    if (_riderLocation != null && _orderStatus == 'enroute') {
      markers.add(
        Marker(
          width: 50,
          height: 50,
          point: _riderLocation!,
          alignment: Alignment.center,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFE21B70),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Icon(
              Icons.motorcycle,
              color: Colors.white,
              size: 25,
            ),
          ),
        ),
      );
    }

    return markers;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Live Order Tracking',
          style: TextStyle(
            color: Color(0xFF222222),
            fontWeight: FontWeight.bold,
          ),
        ),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.location_searching),
            onPressed: _goToUserLocation,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 12),

            // ✅ MAP CONTAINER
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              height: 300,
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
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _userLocation ?? _defaultLocation,
                    initialZoom: 14,
                    onTap: (tapPosition, point) {
                      // ✅ User location select karega
                      setState(() {
                        _userLocation = point;
                      });
                      _showLocationSelected(point);
                    },
                  ),
                  children: [
                    // ✅ OpenStreetMap Tiles
                    TileLayer(
                      urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.e_fooodie',
                    ),

                    // ✅ Marker Layer
                    MarkerLayer(markers: _buildMarkers()),

                    // ✅ Rider Route (Polyline)
                    if (_riderLocation != null && _userLocation != null)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: [
                              _riderLocation!,
                              _userLocation!,
                            ],
                            color: const Color(0xFFE21B70),
                            strokeWidth: 3,
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ✅ Status Card
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Order Status',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF222222),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor().withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _getStatusText(),
                          style: TextStyle(
                            color: _getStatusColor(),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildStatusStep(
                    step: 1,
                    label: 'Order Placed',
                    isComplete: true,
                  ),
                  _buildStatusStep(
                    step: 2,
                    label: 'Restaurant Preparing',
                    isComplete: _orderStatus != 'placed',
                  ),
                  _buildStatusStep(
                    step: 3,
                    label: 'Rider En Route',
                    isComplete: _orderStatus == 'enroute' ||
                        _orderStatus == 'delivered',
                  ),
                  _buildStatusStep(
                    step: 4,
                    label: 'Delivered',
                    isComplete: _orderStatus == 'delivered',
                  ),
                ],
              ),
            ),

            // ✅ Location Details Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '📍 Delivery Location',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF222222),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_userLocation != null)
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Lat: ${_userLocation!.latitude.toStringAsFixed(6)}\nLng: ${_userLocation!.longitude.toStringAsFixed(6)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _goToUserLocation,
                          icon: const Icon(Icons.my_location, size: 16),
                          label: const Text('Center'),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFFE21B70),
                          ),
                        ),
                      ],
                    ),
                  if (_riderLocation != null && _orderStatus == 'enroute')
                    const SizedBox(height: 8),
                  if (_riderLocation != null && _orderStatus == 'enroute')
                    Row(
                      children: [
                        const Icon(
                          Icons.motorcycle,
                          color: Color(0xFFE21B70),
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Rider is ${_calculateDistance()} away',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.green,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ✅ Action Buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        // ✅ Share location
                        _shareLocation();
                      },
                      icon: const Icon(Icons.share_location),
                      label: const Text('Share Location'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFE21B70),
                        side: const BorderSide(color: Color(0xFFE21B70)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // ✅ Contact rider
                        _contactRider();
                      },
                      icon: const Icon(Icons.phone),
                      label: const Text('Call Rider'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE21B70),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // ✅ User Location Par Zoom
  void _goToUserLocation() {
    if (_userLocation != null) {
      _mapController.move(_userLocation!, 15);
    }
  }

  // ✅ Location Selected Dialog
  void _showLocationSelected(LatLng location) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('📍 Location Selected'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Latitude: ${location.latitude.toStringAsFixed(6)}'),
            Text('Longitude: ${location.longitude.toStringAsFixed(6)}'),
            const SizedBox(height: 8),
            const Text(
              'This location will be used for delivery.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _userLocation = location;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('✅ Delivery location updated!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE21B70),
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  // ✅ Distance Calculate Karo
  String _calculateDistance() {
    if (_riderLocation == null || _userLocation == null) return '0';
    double distance = Geolocator.distanceBetween(
      _riderLocation!.latitude,
      _riderLocation!.longitude,
      _userLocation!.latitude,
      _userLocation!.longitude,
    );
    if (distance < 1000) {
      return '${distance.toStringAsFixed(0)} meters';
    } else {
      return '${(distance / 1000).toStringAsFixed(1)} km';
    }
  }

  // ✅ Status Helper Functions
  Color _getStatusColor() {
    switch (_orderStatus) {
      case 'placed':
        return Colors.blue;
      case 'preparing':
        return Colors.orange;
      case 'enroute':
        return const Color(0xFFE21B70);
      case 'delivered':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText() {
    switch (_orderStatus) {
      case 'placed':
        return 'Order Placed';
      case 'preparing':
        return 'Preparing';
      case 'enroute':
        return 'En Route';
      case 'delivered':
        return 'Delivered ✅';
      default:
        return 'Unknown';
    }
  }

  // ✅ Status Step Widget
  Widget _buildStatusStep({
    required int step,
    required String label,
    required bool isComplete,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isComplete ? const Color(0xFF2ECC71) : Colors.grey[300],
            ),
            child: Center(
              child: isComplete
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : Text(
                step.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: isComplete ? const Color(0xFF222222) : Colors.grey,
              fontWeight: isComplete ? FontWeight.w500 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  // ✅ Share Location
  void _shareLocation() {
    if (_userLocation != null) {
      // TODO: Share location via SMS, WhatsApp, etc.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('📍 Location shared with rider!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  // ✅ Contact Rider
  void _contactRider() {
    // TODO: Phone call or message rider
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('📞 Contact Rider'),
        content: const Text('Call rider at: +92-XXX-XXXXXXX'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Make phone call
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE21B70),
              foregroundColor: Colors.white,
            ),
            child: const Text('Call Now'),
          ),
        ],
      ),
    );
  }
}