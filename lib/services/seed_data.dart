import 'package:firebase_database/firebase_database.dart';

class SeedData {
  static final DatabaseReference _db = FirebaseDatabase.instance.ref();

  static Future<void> seedAllData() async {
    await seedRestaurants();
    await seedMenu();
    await seedAdmin();
    print('✅ All data seeded!');
  }

  static Future<void> seedRestaurants() async {
    await _db.child('restaurants').child('rest_001').set({
      'name': 'Pizza Palace',
      'email': 'pizza@email.com',
      'phone': '+1-555-0201',
      'address': '123 Main St',
      'isApproved': true,
      'lat': 34.2000,
      'lng': 72.0400,
    });
    print('✅ Restaurant seeded');
  }

  static Future<void> seedMenu() async {
    final menuRef = _db.child('menu');

    await menuRef.child('item_001').set({
      'restaurantId': 'rest_001',
      'name': 'Margherita Pizza',
      'price': 14.99,
      'category': 'Pizza',
      'imageUrl': '',
      'isAvailable': true,
      'variations': ['Extra Cheese', 'Thin Crust', 'Gluten Free'],
    });

    await menuRef.child('item_002').set({
      'restaurantId': 'rest_001',
      'name': 'Classic Burger',
      'price': 11.99,
      'category': 'Burgers',
      'imageUrl': '',
      'isAvailable': true,
      'variations': ['Double Patty', 'Bacon', 'Veggie Option'],
    });

    print('✅ Menu seeded');
  }

  static Future<void> seedAdmin() async {
    await _db.child('admins').child('admin_001').set({
      'name': 'Super Admin',
      'email': 'admin@efoodie.com',
      'phone': '+1-555-0000',
      'permissions': ['all'],
      'isActive': true,
    });
    print('✅ Admin seeded');
  }
}