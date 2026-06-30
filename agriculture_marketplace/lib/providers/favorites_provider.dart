import 'dart:async';
import 'package:flutter/foundation.dart';
import '../services/supabase_service.dart';

/// FavoritesProvider uses Supabase when available, with a local
/// SharedPreferences cache for unauthenticated or offline use.
class FavoritesProvider extends ChangeNotifier {
  final Set<String> _favorites = {};

  StreamSubscription<dynamic>? _authSub;

  FavoritesProvider() {
    _load();

    // Refresh favorites on auth changes (login/logout)
    _authSub = SupabaseService.authChanges.listen((_) async {
      await _load();
    });
  }

  Future<void> _load() async {
    // If Supabase available and user logged in, load from server
    if (SupabaseService.isInitialized && SupabaseService.currentUser != null) {
      try {
        final userId = SupabaseService.currentUser!.id;
        final rows =
            await SupabaseService.client
                    .from('favorites')
                    .select('product_id')
                    .eq('user_id', userId)
                as List<dynamic>;
        final server = rows
            .map((e) => (e['product_id']?.toString() ?? ''))
            .where((s) => s.isNotEmpty)
            .toList();
        _favorites
          ..clear()
          ..addAll(server);
      } catch (e) {
        // ignore errors but keep local cache
      }
    }

    notifyListeners();
  }

  Future<void> toggle(dynamic id) async {
    final key = id?.toString() ?? '';
    if (key.isEmpty) return;

    final already = _favorites.contains(key);
    if (already) {
      _favorites.remove(key);
    } else {
      _favorites.add(key);
    }
    notifyListeners();

    // Mirror change to server

    // If supabase is available, mirror change to server
    if (SupabaseService.isInitialized && SupabaseService.currentUser != null) {
      final userId = SupabaseService.currentUser!.id;
      try {
        if (already) {
          await SupabaseService.client
              .from('favorites')
              .delete()
              .eq('user_id', userId)
              .eq('product_id', key);
        } else {
          // Insert and ignore conflict on unique(user_id, product_id)
          await SupabaseService.client.from('favorites').insert({
            'user_id': userId,
            'product_id': key,
          });
        }
      } catch (e) {
        // ignore duplicate or network errors
      }
    }
  }

  bool contains(dynamic id) {
    final key = id?.toString() ?? '';
    if (key.isEmpty) return false;
    return _favorites.contains(key);
  }

  List<String> get all => _favorites.toList();

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
