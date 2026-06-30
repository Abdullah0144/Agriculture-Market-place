import 'dart:convert';
import 'dart:io' show File;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:provider/provider.dart';

import '../../providers/user_provider.dart';
import '../../widgets/top_appbar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  String? _profileBase64;
  XFile? _picked;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    _nameController.text = auth.name ?? '';
    _profileBase64 = auth.profileImage;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final f = await _picker.pickImage(source: ImageSource.gallery);
    if (f == null) return;

    // Read bytes from file and set picked image
    final raw = await f.readAsBytes();
    setState(() {
      _picked = f;
    });

    // compress
    Uint8List processed = raw;
    if (!kIsWeb) {
      try {
        final compressed = await FlutterImageCompress.compressWithList(
          raw,
          quality: 88,
          minWidth: 400,
          minHeight: 400,
        );
        if (compressed.isNotEmpty) processed = Uint8List.fromList(compressed);
      } catch (_) {
        processed = raw;
      }
    }

    setState(() {
      _profileBase64 = base64Encode(processed);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<AuthProvider>().updateProfile(
      name: _nameController.text.trim(),
      profileImageBase64: _profileBase64,
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final imageWidget = _profileBase64 != null
        ? (kIsWeb
              ? Image.memory(
                  base64Decode(_profileBase64!),
                  width: 96,
                  height: 96,
                  fit: BoxFit.cover,
                )
              : Image.file(
                  File(_picked?.path ?? ''),
                  width: 96,
                  height: 96,
                  fit: BoxFit.cover,
                ))
        : const Icon(Icons.account_circle, size: 96);

    return Scaffold(
      appBar: TopAppBar(title: 'Profile'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 48,
                  child: ClipOval(child: imageWidget),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter name' : null,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  child: const Text('Save'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
