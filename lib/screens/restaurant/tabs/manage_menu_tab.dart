import 'package:flutter/material.dart';

import '../../../services/firestore_service.dart';
class AddItemFormWidget extends StatefulWidget {
  final String restaurantId;

  const AddItemFormWidget({super.key, required this.restaurantId});

  @override
  State<AddItemFormWidget> createState() => _AddItemFormWidgetState();
}

class _AddItemFormWidgetState extends State<AddItemFormWidget> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _categoryController = TextEditingController();
  final _descController = TextEditingController();
  final _imageUrlController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // 🖼️ URL change hone par Preview Update karne ke liye listener
    _imageUrlController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _categoryController.dispose();
    _descController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _onAddNewItemButtonPressed() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final String rawImageUrl = _imageUrlController.text.trim();

      Map<String, dynamic> newItem = {
        'name': _nameController.text.trim(),
        'price': double.tryParse(_priceController.text.trim()) ?? 0.0,
        'category': _categoryController.text.trim().isEmpty
            ? 'General'
            : _categoryController.text.trim(),
        'imageUrl': rawImageUrl,
        'isAvailable': true,
        'description': _descController.text.trim(),
        'createdAt': DateTime.now().toIso8601String(),
      };

      // 📡 Firebase RTDB Mein Save
      await RTDBService.addMenuItemAutoKey(widget.restaurantId, newItem);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Item added successfully to menu!'),
            backgroundColor: Colors.green,
          ),
        );

        // Form reset karein
        _nameController.clear();
        _priceController.clear();
        _categoryController.clear();
        _descController.clear();
        _imageUrlController.clear();

        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error adding item: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String currentUrl = _imageUrlController.text.trim();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Add New Menu Item',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // 🖼️ LIVE IMAGE PREVIEW BOX
            if (currentUrl.isNotEmpty) ...[
              Container(
                height: 140,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    currentUrl,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(child: CircularProgressIndicator());
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.broken_image, color: Colors.red, size: 36),
                            SizedBox(height: 4),
                            Text('Invalid Image URL', style: TextStyle(color: Colors.red, fontSize: 12)),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // 📌 Item Name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Item Name',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v == null || v.trim().isEmpty ? 'Please enter item name' : null,
            ),
            const SizedBox(height: 12),

            // 📌 Item Price
            TextFormField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Price (\$)',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Please enter item price';
                if (double.tryParse(v.trim()) == null) return 'Enter a valid number';
                return null;
              },
            ),
            const SizedBox(height: 12),

            // 📌 Image URL Input Box
            TextFormField(
              controller: _imageUrlController,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                labelText: 'Image Link/URL (Optional)',
                hintText: 'https://images.unsplash.com/...',
                prefixIcon: const Icon(Icons.link),
                suffixIcon: currentUrl.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => _imageUrlController.clear(),
                )
                    : null,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // 📌 Category
            TextFormField(
              controller: _categoryController,
              decoration: const InputDecoration(
                labelText: 'Category (e.g. Pizza, Burgers)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // 📌 Description
            TextFormField(
              controller: _descController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            // 📌 Submit Button
            ElevatedButton(
              onPressed: _isLoading ? null : _onAddNewItemButtonPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE21B70),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: _isLoading
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
                  : const Text('Save Item', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}