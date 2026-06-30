import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:agriculture_marketplace/main.dart';
import 'package:agriculture_marketplace/providers/user_provider.dart';
import 'package:agriculture_marketplace/providers/theme_provider.dart';
import 'package:agriculture_marketplace/services/supabase_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    // Mock SharedPreferences
    SharedPreferences.setMockInitialValues({});

    // Initialize Supabase with dummy values for testing
    await SupabaseService.initialize(
      url: 'https://example.supabase.co',
      anonKey: 'dummy-key',
    );
  });

  testWidgets('Basic widget test with MyApp', (WidgetTester tester) async {
    // Create dummy providers
    final authProvider = AuthProvider();
    final themeProvider = ThemeProvider();

    // Load themeProvider if it has async init (optional)
    await themeProvider.load();

    // Build app with required providers (MyApp handles CropDBLayer internally)
    await tester.pumpWidget(
      MyApp(authProvider: authProvider, themeProvider: themeProvider),
    );

    // Trigger a frame
    await tester.pumpAndSettle();

    // Example check: verify a widget from your splash screen is present
    expect(find.byType(MaterialApp), findsOneWidget);

    // If you have specific UI elements, you can test them here
    // For example, checking if "Login" button exists:
    // expect(find.text('Login'), findsWidgets);
  });
}
