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

/// Lazily initializes all GED local storage directories.
final storageDirectoriesProvider =
    FutureProvider<AppStorageDirectories>((ref) {
  return ref.watch(localStorageServiceProvider).initialize();
});

/// Reports total bytes currently used by GED managed directories.
final storageUsageBytesProvider = FutureProvider<int>((ref) {
  return ref.watch(localStorageServiceProvider).calculateTotalSizeBytes();
});

