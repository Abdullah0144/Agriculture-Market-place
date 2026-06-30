import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'crop_db_layer.dart';

class AddCropScreen extends StatefulWidget {
  const AddCropScreen({super.key});

  @override
  State<AddCropScreen> createState() => _AddCropScreenState();
}

class _AddCropScreenState extends State<AddCropScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();

  void addCrop(BuildContext context) {
    final cropDB = Provider.of<CropDBLayer>(context, listen: false);

    if (nameController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter a crop name')));
      return;
    }

    final price = double.tryParse(priceController.text.trim());
    if (priceController.text.isEmpty || price == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid price')),
      );
      return;
    }

    if (price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Price must be greater than 0')),
      );
      return;
    }

    // Use addSimpleCrop helper for name+price
    cropDB.addSimpleCrop(nameController.text.trim(), price);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${nameController.text.trim()} added successfully'),
      ),
    );

    nameController.clear();
    priceController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Crop"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Crop Name"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Price"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => addCrop(context),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text("Add Crop"),
            ),
          ],
        ),
      ),
    );
  }
}
