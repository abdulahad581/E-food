import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:e_fooodie/screens/restaurant/widgets/add_item_form_widget.dart';
import 'package:e_fooodie/providers/restaurant/restaurant_menu_provider.dart';

import '../tabs/manage_menu_tab.dart';

class ManageMenuTab extends ConsumerWidget {
  const ManageMenuTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menuItems = ref.watch(restaurantMenuProvider);
    final menuNotifier = ref.read(restaurantMenuProvider.notifier);

    const String currentRestaurantId = 'rest_001';

    return SingleChildScrollView(
      child: Column(
        children: [
          // ✅ Add Item Form
          const AddItemFormWidget(restaurantId: currentRestaurantId),
          const Divider(height: 1),

          // ✅ Menu List
          menuItems.isEmpty
              ? const Padding(
            padding: EdgeInsets.all(32.0),
            child: Center(
              child: Text(
                'No menu items added',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 16,
                ),
              ),
            ),
          )
              : ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: menuItems.length,
            itemBuilder: (context, index) {
              final item = menuItems[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ✅ Image/Icon
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE21B70).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Icon(
                              Icons.restaurant,
                              size: 24,
                              color: const Color(0xFFE21B70).withOpacity(0.5),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),

                        // ✅ Basic Details (Name, Price, Category)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF222222),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '\$${item.price.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFFE21B70),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                item.category,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // ✅ Availability Toggle
                        Switch(
                          value: item.isAvailable,
                          onChanged: (_) {
                            menuNotifier.toggleAvailability(item.id);
                          },
                          activeColor: const Color(0xFF2ECC71),
                          inactiveThumbColor: Colors.grey,
                          inactiveTrackColor: Colors.grey[300],
                        ),

                        // ✅ Delete Button
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Color(0xFFE74C3C),
                          ),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Delete Item'),
                                content: const Text(
                                  'Are you sure you want to delete this item?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      menuNotifier.deleteFoodItem(item.id);
                                      Navigator.pop(context);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Item deleted! 🗑️'),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    },
                                    style: TextButton.styleFrom(
                                      foregroundColor: const Color(0xFFE74C3C),
                                    ),
                                    child: const Text('Delete'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),

                    // 🟢 1. Item Description Section
                    if (item.description.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      const Divider(height: 12),
                      Text(
                        item.description,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[700],
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],

                    // 🟢 2. Restaurant Location Section
                    if (item.restaurantAddress.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            size: 14,
                            color: Color(0xFFE21B70),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item.restaurantAddress,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}