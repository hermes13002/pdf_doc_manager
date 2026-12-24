import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../storage/app_storage_directories.dart';
import '../storage/local_storage_service.dart';

/// Singleton Drift database provider, closed automatically when disposed.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

/// Local filesystem manager provider.
final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});

/// Lazily initializes all VeloLeaf local storage directories and cleans up
/// stale temporary files (> 24h old) in the background.
final storageDirectoriesProvider =
    FutureProvider<AppStorageDirectories>((ref) async {
  final service = ref.watch(localStorageServiceProvider);
  final dirs = await service.initialize();
  // Best-effort background cleanup; never blocks startup or recent shares.
  // ignore: unawaited_futures
  service.cleanupStaleTempFiles();
  return dirs;
});

/// Reports total bytes currently used by GED managed directories.
final storageUsageBytesProvider = FutureProvider<int>((ref) {
  return ref.watch(localStorageServiceProvider).calculateTotalSizeBytes();
});

