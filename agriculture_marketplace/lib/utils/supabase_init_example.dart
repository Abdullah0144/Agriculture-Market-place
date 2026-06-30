// Example: How to initialize Supabase in your main.dart
//
// Replace your current main() function with this:

/*
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/supabase_service.dart';
import 'providers/user_provider.dart';
import 'providers/product_provider.dart';
// ... other imports

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase BEFORE anything else
  try {
    await SupabaseService.initialize();
    print('Supabase initialized successfully');
  } catch (e) {
    print('Failed to initialize Supabase: $e');
    // Handle error - maybe show a dialog or use fallback
  }
  
  // Initialize your providers
  final authProvider = AuthProvider();
  // Note: CropDBLayer is deprecated - use ProductProvider instead
  // final cropDBLayer = CropDBLayer(); // ❌ Deprecated - use ProductProvider
  final themeProvider = ThemeProvider();
  
  // Load user if exists
  await authProvider.loadUser();
  
  runApp(MyApp(
    authProvider: authProvider,
    // cropDBLayer: cropDBLayer, // ❌ Deprecated - ProductProvider is used instead
    themeProvider: themeProvider,
  ));
}
*/








