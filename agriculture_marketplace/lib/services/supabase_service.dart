import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config.dart';

class SupabaseService {
	SupabaseService._();

	static bool _initialized = false;

	static final StreamController<User?> _authController = StreamController<User?>.broadcast();

	/// Stream that emits the current `User?` when auth state changes.
	static Stream<User?> get authChanges => _authController.stream;

	static bool get isInitialized => _initialized;

	static SupabaseClient get client {
		if (!_initialized) throw Exception('SupabaseService not initialized');
		return Supabase.instance.client;
	}

	static User? get currentUser => _initialized ? client.auth.currentUser : null;

	/// Initialize Supabase using values from `lib/config.dart` unless
	/// explicit values are provided.
	static Future<void> initialize({String? url, String? anonKey}) async {
		if (_initialized) return;
		final supabaseUrl = url ?? SUPABASE_URL;
		final supabaseAnon = anonKey ?? SUPABASE_ANON_KEY;
		await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnon);
		_initialized = true;

		// Emit current user immediately
		_authController.add(Supabase.instance.client.auth.currentUser);

		// Relay Supabase auth state changes into our stream
		try {
			Supabase.instance.client.auth.onAuthStateChange.listen((event) {
				try {
					final session = event.session;
					_authController.add(session?.user ?? Supabase.instance.client.auth.currentUser);
				} catch (_) {
					_authController.add(Supabase.instance.client.auth.currentUser);
				}
			});
		} catch (_) {
			// If the supabase client doesn't expose a stream in this version,
			// just fall back to emitting current user and rely on callers
			// to re-check `SupabaseService.currentUser` as needed.
		}
	}
}
