import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../utils/migrate_local_to_supabase.dart';
import '../../services/supabase_service.dart';

class MigrationScreen extends StatefulWidget {
  const MigrationScreen({super.key});

  @override
  State<MigrationScreen> createState() => _MigrationScreenState();
}

class _MigrationScreenState extends State<MigrationScreen> {
  String _log = '';
  bool _running = false;

  void _append(String s) {
    setState(() {
      _log = '$_log\n$s';
    });
  }

  Future<void> _runMigration() async {
    if (!kDebugMode) return;
    if (!SupabaseService.isInitialized || SupabaseService.currentUser == null) {
      _append('Supabase not initialized or user not signed in.');
      return;
    }

    setState(() {
      _running = true;
      _log = '';
    });

    try {
      _append('Migrating products...');
      await migrateProductsFromLocal();
      _append('Products migrated.');

      _append('Migrating favorites...');
      await migrateFavoritesFromLocal();
      _append('Favorites migrated.');

      _append('Done.');
    } catch (e) {
      _append('Migration failed: $e');
    } finally {
      setState(() {
        _running = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dev: Run Migration')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              onPressed: _running ? null : _runMigration,
              child: const Text('Run local -> Supabase migration'),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(
                child: SelectableText(_log.isEmpty ? 'No logs yet.' : _log),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
