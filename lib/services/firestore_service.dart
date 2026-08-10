import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

class RTDBService {
  // ✅ FORCE CORRECT DATABASE URL
  static final FirebaseDatabase _database = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: 'https://e-fooodie-default-rtdb.asia-southeast1.firebasedatabase.app',
  );

  static final DatabaseReference _db = _database.ref();
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static String getCurrentUserId() {
    return _auth.currentUser?.uid ?? '';
  }

  // ========== USERS ==========
  static Future<DataSnapshot> getUser(String uid) async {
    try {
      print('📡 Getting user from RTDB: $uid');
      final snapshot = await _db.child('users').child(uid).get();
      print('📡 User exists: ${snapshot.exists}');
      return snapshot;
    } catch (e) {
      print('❌ RTDB Error: $e');
      rethrow;
    }
  }

  static Future<void> createUser(String uid, Map<String, dynamic> userData) async {
    await _db.child('users').child(uid).set(userData);
    print('✅ User created in RTDB: $uid');
  }

  static Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _db.child('users').child(uid).update(data);
  }

  static Stream<DatabaseEvent> streamUser(String uid) {
    return _db.child('users').child(uid).onValue;
  }

  // ========== RESTAURANTS ==========
  static Future<void> createRestaurant(String restaurantId, Map<String, dynamic> data) async {
    await _db.child('restaurants').child(restaurantId).set(data);
  }

  static Stream<DatabaseEvent> streamRestaurants() {
    return _db.child('restaurants').onValue;
  }

  static Future<void> updateRestaurant(String restaurantId, Map<String, dynamic> data) async {
    await _db.child('restaurants').child(restaurantId).update(data);
  }

  // ========== RESTAURANT MENU ==========
  /// Custom Item ID ke saath menu item save karne ke liye
  static Future<void> addMenuItem(String restaurantId, String itemId, Map<String, dynamic> data) async {
    await _db.child('restaurants').child(restaurantId).child('menu').child(itemId).set(data);
    print('✅ Item added under custom ID ($itemId) for restaurant: $restaurantId');
  }

  /// Auto-generated Firebase unique key (push) ke saath naya item add karne ke liye
  static Future<String> addMenuItemAutoKey(String restaurantId, Map<String, dynamic> data) async {
    final newItemRef = _db.child('restaurants').child(restaurantId).child('menu').push();

    // Auto-generated ID ko map mein bhi append kar dete hain
    final itemData = {
      ...data,
      'itemId': newItemRef.key,
      'createdAt': DateTime.now().toIso8601String(),
    };

    await newItemRef.set(itemData);
    print('✅ New item added with auto key: ${newItemRef.key}');
    return newItemRef.key ?? '';
  }

  /// Specific Restaurant ka Menu Realtime stream karne ke liye (Customer/Admin view)
  static Stream<DatabaseEvent> streamMenu(String restaurantId) {
    return _db.child('restaurants').child(restaurantId).child('menu').onValue;
  }

  /// Single Menu Item details update karne ke liye
  static Future<void> updateMenuItem(String restaurantId, String itemId, Map<String, dynamic> data) async {
    await _db.child('restaurants').child(restaurantId).child('menu').child(itemId).update(data);
  }

  /// Menu Item availability toggle karne ke liye (In-Stock / Out-of-Stock)
  static Future<void> toggleMenuItemAvailability(String restaurantId, String itemId, bool isAvailable) async {
    await _db.child('restaurants').child(restaurantId).child('menu').child(itemId).update({
      'isAvailable': isAvailable,
    });
  }

  /// Menu Item delete karne ke liye
  static Future<void> deleteMenuItem(String restaurantId, String itemId) async {
    await _db.child('restaurants').child(restaurantId).child('menu').child(itemId).remove();
    print('🗑️ Item $itemId removed from restaurant $restaurantId');
  }

  // ========== ORDERS ==========
  static Future<void> createOrder(String orderId, Map<String, dynamic> orderData) async {
    await _db.child('orders').child(orderId).set(orderData);
  }

  static Stream<DatabaseEvent> streamAllOrders() {
    return _db.child('orders').onValue;
  }

  static Stream<DatabaseEvent> streamRestaurantOrders(String restaurantId) {
    return _db.child('orders').orderByChild('restaurantId').equalTo(restaurantId).onValue;
  }

  static Future<void> updateOrder(String orderId, Map<String, dynamic> data) async {
    await _db.child('orders').child(orderId).update(data);
  }

  // ========== DELIVERIES ==========
  static Future<void> createDelivery(String deliveryId, Map<String, dynamic> data) async {
    await _db.child('deliveries').child(deliveryId).set(data);
  }

  static Stream<DatabaseEvent> streamDeliveries() {
    return _db.child('deliveries').onValue;
  }

  static Stream<DatabaseEvent> streamDelivery(String deliveryId) {
    return _db.child('deliveries').child(deliveryId).onValue;
  }

  static Stream<DatabaseEvent> streamRiderDeliveries(String riderId) {
    return _db.child('deliveries').orderByChild('riderId').equalTo(riderId).onValue;
  }

  static Future<void> updateDelivery(String deliveryId, Map<String, dynamic> data) async {
    await _db.child('deliveries').child(deliveryId).update(data);
  }

  // ========== ADMINS ==========
  static Future<void> createAdmin(String adminId, Map<String, dynamic> data) async {
    await _db.child('admins').child(adminId).set(data);
  }

  static Stream<DatabaseEvent> streamAdmins() {
    return _db.child('admins').onValue;
  }

  static Future<DataSnapshot> getAdmin(String adminId) async {
    return await _db.child('admins').child(adminId).get();
  }

  static Future<void> updateAdmin(String adminId, Map<String, dynamic> data) async {
    await _db.child('admins').child(adminId).update(data);
  }

  static Future<void> updateAdminLastLogin(String adminId) async {
    await _db.child('admins').child(adminId).update({
      'lastLogin': DateTime.now().toIso8601String(),
    });
  }

  static Future<void> deleteAdmin(String adminId) async {
    await _db.child('admins').child(adminId).remove();
  }

  // ========== CART ==========
  static Future<void> addToCart(String userId, String itemId, Map<String, dynamic> data) async {
    await _db.child('users').child(userId).child('cart').child(itemId).set(data);
  }

  static Future<void> removeFromCart(String userId, String itemId) async {
    await _db.child('users').child(userId).child('cart').child(itemId).remove();
  }

  static Stream<DatabaseEvent> streamCart(String userId) {
    return _db.child('users').child(userId).child('cart').onValue;
  }

  static Future<void> clearCart(String userId) async {
    await _db.child('users').child(userId).child('cart').remove();
  }

  // ========== AVAILABLE DELIVERIES ==========
  static Stream<DatabaseEvent> streamAvailableDeliveries() {
    return _db.child('deliveries').orderByChild('status').equalTo('available').onValue;
  }
}