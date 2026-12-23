import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../recipients/presentation/providers/recipient_providers.dart';
import '../../data/repositories/drift_share_history_repository.dart';
import '../../data/services/document_sharing_service.dart';
import '../../data/services/share_plus_launcher.dart';
import '../../domain/models/share_record.dart';
import '../../domain/repositories/share_history_repository.dart';
import '../../domain/services/platform_share_launcher.dart';

final shareHistoryRepositoryProvider = Provider<ShareHistoryRepository>((ref) {
  return DriftShareHistoryRepository(ref.watch(appDatabaseProvider));
});

final platformShareLauncherProvider = Provider<PlatformShareLauncher>((ref) {
  return const SharePlusLauncher();
});

final documentSharingServiceProvider = Provider<DocumentSharingService>((ref) {
  return DocumentSharingService(
    storageService: ref.watch(localStorageServiceProvider),
    shareHistoryRepository: ref.watch(shareHistoryRepositoryProvider),
    recipientRepository: ref.watch(recipientRepositoryProvider),
    shareLauncher: ref.watch(platformShareLauncherProvider),
  );
});

final recentShareHistoryProvider = StreamProvider<List<ShareRecord>>((ref) {
  return ref.watch(shareHistoryRepositoryProvider).watchRecent(limit: 30);
});

final documentShareHistoryProvider =
    StreamProvider.autoDispose.family<List<ShareRecord>, String>((ref, docId) {
  return ref.watch(shareHistoryRepositoryProvider).watchForDocument(docId);
});
