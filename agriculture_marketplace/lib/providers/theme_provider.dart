import 'package:flutter/material.dart';
import '../services/supabase_service.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.light;

  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  Future<void> load() async {
    if (!SupabaseService.isInitialized) {
      _mode = ThemeMode.light;
      notifyListeners();
      return;
    }

    try {
      final user = SupabaseService.currentUser;
      if (user != null) {
        final profile = await SupabaseService.client
            .from('user_profiles')
            .select('theme_mode')
            .eq('id', user.id)
            .maybeSingle();

        final saved = profile?['theme_mode'] as String?;
        switch (saved) {
          case 'dark':
            _mode = ThemeMode.dark;
            break;
          case 'light':
            _mode = ThemeMode.light;
            break;
          case 'system':
            _mode = ThemeMode.system;
            break;
          default:
            _mode = ThemeMode.light;
        }
      }
    } catch (e) {
      debugPrint('Error loading theme: $e');
      _mode = ThemeMode.light;
    }
    notifyListeners();
  }

  Future<void> setMode(ThemeMode mode) async {
    _mode = mode;
    notifyListeners(); // Update UI immediately for snappy response

    // Fire-and-forget: persist to database without blocking UI
    _persistThemeToDatabase(mode);
  }

  /// Persists theme preference to Supabase (non-blocking)
  void _persistThemeToDatabase(ThemeMode mode) async {
    if (!SupabaseService.isInitialized) return;

    try {
      final user = SupabaseService.currentUser;
      if (user != null) {
        final value = switch (mode) {
          ThemeMode.light => 'light',
          ThemeMode.dark => 'dark',
          ThemeMode.system => 'system',
        };

        await SupabaseService.client.from('user_profiles').upsert({
          'id': user.id,
          'theme_mode': value,
        });
      }
    } catch (e) {
      debugPrint('Error saving theme: $e');
    }
  }

  Future<void> toggleDark(bool value) =>
      setMode(value ? ThemeMode.dark : ThemeMode.light);
}
