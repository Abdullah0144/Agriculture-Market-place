import 'dart:convert';
import 'dart:io' show File;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../theme/theme.dart';
import '../../widgets/top_appbar.dart';

class EditCropScreen extends StatefulWidget {
  final Map<String, dynamic> crop;
  const EditCropScreen({super.key, required this.crop});

  @override
  State<EditCropScreen> createState() => _EditCropScreenState();
}

class _EditCropScreenState extends State<EditCropScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _quantity;
  late final TextEditingController _price;
  final ImagePicker _picker = ImagePicker();
  XFile? _pickedImage;
  String? _pickedImageBase64;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final auth = context.read<AuthProvider>();
      if (auth.role != 'Farmer') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Only farmers can edit crops')),
        );
        Navigator.of(context).pop();
      }
    });

    _title = TextEditingController(text: widget.crop['title'] ?? '');
    _quantity = TextEditingController(
      text: (widget.crop['quantity'] ?? '').toString(),
    );
    _price = TextEditingController(
      text: (widget.crop['price'] ?? '').toString(),
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _quantity.dispose();
    _price.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final Map<String, dynamic> result = {
      'title': _title.text.trim(),
      'quantity': int.tryParse(_quantity.text.trim()) ?? 0,
      'price': double.tryParse(_price.text.trim()) ?? 0,
    };

    if (_pickedImage != null) {
      result['image'] = _pickedImage!.path;
      result['isLocal'] = true;
      result['imageData'] = _pickedImageBase64;
    }

    Navigator.pop(context, result);
  }

  Future<void> _pickImage() async {
    final f = await _picker.pickImage(source: ImageSource.gallery);
    if (f == null) return;

    final raw = await f.readAsBytes();

    // compress
    Uint8List processed = raw;
    if (!kIsWeb) {
      try {
        final compressed = await FlutterImageCompress.compressWithList(
          raw,
          quality: 85,
          minWidth: 800,
          minHeight: 600,
        );
        if (compressed.isNotEmpty) processed = Uint8List.fromList(compressed);
      } catch (_) {
        processed = raw;
      }
    }

    _pickedImageBase64 = base64Encode(processed);
    setState(() {
      _pickedImage = f;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: TopAppBar(
        title: 'Edit Crop',
        actions: [
          TextButton(
            onPressed: _save,
            child: Text(
              'Save',
              style: TextStyle(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Image preview / replace
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    color: theme.colorScheme.surfaceContainerHighest,
                    border: Border.all(color: theme.colorScheme.outline),
                    image: _pickedImage != null
                        ? DecorationImage(
                            image: kIsWeb
                                ? NetworkImage(_pickedImage!.path)
                                : FileImage(File(_pickedImage!.path))
                                      as ImageProvider,
                            fit: BoxFit.cover,
                          )
                        : (widget.crop['isLocal'] == true &&
                              widget.crop['imageData'] != null)
                        ? DecorationImage(
                            image: MemoryImage(
                              base64Decode(widget.crop['imageData']),
                            ),
                            fit: BoxFit.cover,
                          )
                        : (widget.crop['image'] != null)
                        ? DecorationImage(
                            image: AssetImage(widget.crop['image']),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child:
                      (_pickedImage == null &&
                          widget.crop['imageData'] == null &&
                          widget.crop['image'] == null)
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_a_photo_outlined,
                              size: 48,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'Tap to change photo',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        )
                      : null,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              TextFormField(
                controller: _title,
                decoration: const InputDecoration(
                  labelText: 'Crop name',
                  prefixIcon: Icon(Icons.agriculture_outlined),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter name' : null,
              ),
              const SizedBox(height: AppSpacing.md),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _price,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Price',
                        prefixIcon: Icon(Icons.attach_money),
                        suffixText: '/ kg',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter price'
                          : null,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: TextFormField(
                      controller: _quantity,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Quantity',
                        prefixIcon: Icon(Icons.scale_outlined),
                        suffixText: 'kg',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter quantity'
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),

              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Save Changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
