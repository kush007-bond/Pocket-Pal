import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'package:pocket_pal/core/utils/logger.dart';

part 'database.g.dart';

/// Database service for local data persistence using Drift.
///
/// Tables will be added as the app develops:
/// - AIModels table for caching model catalog
/// - Conversations table for chat history
/// - Messages table for individual messages
/// - Settings table for user preferences
@DriftDatabase(tables: [])
class AppDatabase extends _$AppDatabase {
  AppDatabase._() : super(_openConnection());

  static AppDatabase? _instance;

  /// Get the singleton instance.
  static AppDatabase get instance {
    _instance ??= AppDatabase._();
    return _instance!;
  }

  @override
  int get schemaVersion => 1;

  /// Open the database connection.
  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'pocket_pal');
  }

  /// Dispose the database singleton.
  static Future<void> dispose() async {
    if (_instance != null) {
      await _instance!.close();
      _instance = null;
    }
  }

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        AppLogger.i('Creating database tables...');
        await m.createAll();
        AppLogger.i('Database tables created successfully');
      },
      onUpgrade: (Migrator m, int from, int to) async {
        AppLogger.i('Migrating database from v$from to v$to');
        // Add migration logic here as schema evolves
      },
    );
  }
}

/// Database service wrapper for initialization.
class DatabaseService {
  DatabaseService._();

  static bool _initialized = false;

  /// Check if database is initialized.
  static bool get isInitialized => _initialized;

  /// Get the database instance.
  static AppDatabase get instance => AppDatabase.instance;

  /// Initialize the database.
  static Future<void> init() async {
    if (_initialized) {
      AppLogger.w('Database already initialized');
      return;
    }

    try {
      AppLogger.i('Initializing Drift database...');

      // Access the instance to ensure it's created
      final _ = AppDatabase.instance;

      _initialized = true;
      AppLogger.i('Drift database initialized successfully');
    } catch (e, stack) {
      AppLogger.e('Failed to initialize database', e, stack);
      rethrow;
    }
  }

  /// Close the database.
  static Future<void> close() async {
    await AppDatabase.dispose();
    _initialized = false;
  }
}
