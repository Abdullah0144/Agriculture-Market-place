import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../widgets/top_appbar.dart';
import '../../services/product_service.dart';
import '../../services/supabase_service.dart';
import '../../theme/theme.dart';

import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';

class PostCropScreen extends StatefulWidget {
  const PostCropScreen({super.key});

  @override
  State<PostCropScreen> createState() => _PostCropScreenState();
}

class _PostCropScreenState extends State<PostCropScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cropNameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _productService = ProductService();

  final ImagePicker _picker = ImagePicker();

  XFile? _pickedImage;
  Uint8List? _imageBytes;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final auth = context.read<AuthProvider>();
      if (auth.role != 'Farmer') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Only farmers can post crops')),
        );
        Navigator.of(context).pop();
      }
    });
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile == null) return;
    // Read raw bytes from picked file
    final rawBytes = await pickedFile.readAsBytes();
    setState(() => _pickedImage = pickedFile);

    // Compress on non-web platforms
    Uint8List processed = rawBytes;
    if (!kIsWeb) {
      try {
        final compressed = await FlutterImageCompress.compressWithList(
          rawBytes,
          quality: 85,
          minWidth: 800,
          minHeight: 600,
        );
        if (compressed.isNotEmpty) processed = Uint8List.fromList(compressed);
      } catch (_) {
        processed = rawBytes;
      }
    }

    _imageBytes = processed;
  }

  Future<void> _submitCrop() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _uploading = true);

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      String? imageUrl;
      String? uploadError;

      // Upload image to Supabase Storage if available
      if (_imageBytes != null && SupabaseService.isInitialized) {
        // Retry upload up to 3 times
        for (int attempt = 1; attempt <= 3; attempt++) {
          try {
            final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
            imageUrl = await _productService.uploadProductImageFromBytes(
              _imageBytes!,
              fileName,
            );
            uploadError = null;
            break; // Success - exit retry loop
          } catch (e) {
            uploadError = e.toString();
            debugPrint('Image upload attempt $attempt failed: $e');
            if (attempt < 3) {
              await Future.delayed(Duration(milliseconds: 500 * attempt));
            }
          }
        }

        // Show warning if upload failed but continue with local fallback
        if (imageUrl == null && uploadError != null) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                'Image upload failed. Using local storage. Error: $uploadError',
              ),
              duration: const Duration(seconds: 4),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }

      // Prepare result map
      final result = {
        'title': _cropNameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'quantity': int.parse(_quantityController.text.trim()),
        'price': double.parse(_priceController.text.trim()),
      };

      // Add image data
      if (imageUrl != null) {
        result['image_url'] = imageUrl;
        result['isLocal'] = false;
      } else if (_imageBytes != null) {
        // Fallback to local base64
        result['imageData'] = base64Encode(_imageBytes!);
        result['isLocal'] = true;
        if (_pickedImage != null) {
          result['image'] = _pickedImage!.path;
        }
      }

      if (!mounted) return;
      navigator.pop(result);
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Error preparing crop: $e')),
      );
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: TopAppBar(title: 'Post New Crop'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Image Picker
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(color: theme.colorScheme.outline),
                    image: _imageBytes != null
                        ? DecorationImage(
                            image: MemoryImage(_imageBytes!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: _imageBytes == null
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
                              'Tap to add photo',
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

              // Form Fields
              TextFormField(
                controller: _cropNameController,
                decoration: const InputDecoration(
                  labelText: 'Crop Name',
                  prefixIcon: Icon(Icons.eco_outlined),
                ),
                validator: (v) =>
                    v?.isEmpty ?? true ? 'Please enter crop name' : null,
              ),
              const SizedBox(height: AppSpacing.md),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Price',
                        prefixIcon: Icon(Icons.attach_money),
                        suffixText: '/ kg',
                      ),
                      validator: (v) {
                        if (v?.isEmpty ?? true) return 'Required';
                        if (double.tryParse(v!) == null) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: TextFormField(
                      controller: _quantityController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Quantity',
                        prefixIcon: Icon(Icons.scale_outlined),
                        suffixText: 'kg',
                      ),
                      validator: (v) {
                        if (v?.isEmpty ?? true) return 'Required';
                        if (int.tryParse(v!) == null) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  prefixIcon: Icon(Icons.description_outlined),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              // Submit Button
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _uploading ? null : _submitCrop,
                  child: _uploading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Post Crop'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
