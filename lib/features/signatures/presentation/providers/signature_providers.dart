import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/repositories/drift_signature_repository.dart';
import '../../data/services/signature_storage_service.dart';
import '../../domain/models/saved_signature.dart';
import '../../domain/repositories/signature_repository.dart';

final signatureRepositoryProvider = Provider<SignatureRepository>((ref) {
  return DriftSignatureRepository(ref.watch(appDatabaseProvider));
});

final signatureStorageServiceProvider = Provider<SignatureStorageService>((ref) {
  return SignatureStorageService(
    storageService: ref.watch(localStorageServiceProvider),
    signatureRepository: ref.watch(signatureRepositoryProvider),
  );
});

final savedSignaturesProvider = StreamProvider<List<SavedSignature>>((ref) {
  return ref.watch(signatureRepositoryProvider).watchAll();
});
