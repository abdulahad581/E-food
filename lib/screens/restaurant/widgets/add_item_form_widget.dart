import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:e_fooodie/screens/restaurant/widgets/add_item_form_widget.dart';
import 'package:e_fooodie/providers/restaurant/restaurant_menu_provider.dart';
import 'package:e_fooodie/models/food_item.dart';

import '../tabs/manage_menu_tab.dart';

class ManageMenuTab extends ConsumerWidget {
  const ManageMenuTab({super.key});

  // 🟢 Edit Dialog / Sheet Functionality
  void _showEditBottomSheet(BuildContext context, WidgetRef ref, FoodItem item) {
    final nameController = TextEditingController(text: item.name);
    final priceController = TextEditingController(text: item.price.toString());
    final categoryController = TextEditingController(text: item.category);
    final descriptionController = TextEditingController(text: item.description);
    final addressController = TextEditingController(text: item.restaurantAddress);
    final imageController = TextEditingController(text: item.imageUrl);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            top: 20,
            left: 20,
            right: 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Edit Food Item ✏️',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    )
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Item Name', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Price (\$)', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: categoryController,
                  decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: imageController,
                  decoration: const InputDecoration(labelText: 'Image Link/URL', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                // 🟢 Description Field (Auto-Filled)
                TextField(
                  controller: descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: addressController,
                  decoration: const InputDecoration(labelText: 'Restaurant Address', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE21B70),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () {
                      final updatedItem = item.copyWith(
                        name: nameController.text.trim(),
                        price: double.tryParse(priceController.text.trim()) ?? item.price,
                        category: categoryController.text.trim(),
                        imageUrl: imageController.text.trim(),
                        description: descriptionController.text.trim(), // 🟢 Updated Description
                        restaurantAddress: addressController.text.trim(),
                      );

                      // 🟢 Provider Mein Update Call Karein
                      ref.read(restaurantMenuProvider.notifier).updateFoodItem(updatedItem);

                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Item updated successfully! 🎉'),
                          backgroundColor: Color(0xFF2ECC71),
                        ),
                      );
                    },
                    child: const Text('Update Item', style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }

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

                        // ✅ Basic Details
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

                        // 🟢 EDIT BUTTON (Added)
                        IconButton(
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: Color(0xFF2980B9),
                          ),
                          onPressed: () {
                            _showEditBottomSheet(context, ref, item);
                          },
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

                    // 🟢 Item Description Section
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

                    // 🟢 Restaurant Location Section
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