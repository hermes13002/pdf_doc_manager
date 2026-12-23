import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/repositories/drift_recipient_repository.dart';
import '../../domain/models/recipient.dart';
import '../../domain/repositories/recipient_repository.dart';

final recipientRepositoryProvider = Provider<RecipientRepository>((ref) {
  return DriftRecipientRepository(ref.watch(appDatabaseProvider));
});

class RecipientSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void update(String value) => state = value;

  void clear() => state = '';
}

final recipientSearchQueryProvider =
    NotifierProvider<RecipientSearchQueryNotifier, String>(
  RecipientSearchQueryNotifier.new,
);

class RecipientSortOrderNotifier extends Notifier<RecipientSortOrder> {
  @override
  RecipientSortOrder build() => RecipientSortOrder.name;

  void update(RecipientSortOrder order) => state = order;
}

final recipientSortOrderProvider =
    NotifierProvider<RecipientSortOrderNotifier, RecipientSortOrder>(
  RecipientSortOrderNotifier.new,
);

final recipientsListProvider = StreamProvider<List<Recipient>>((ref) {
  final query = ref.watch(recipientSearchQueryProvider);
  final sortOrder = ref.watch(recipientSortOrderProvider);
  return ref.watch(recipientRepositoryProvider).watchAll(
        query: query,
        sortOrder: sortOrder,
      );
});

final recentRecipientsProvider = StreamProvider<List<Recipient>>((ref) {
  return ref.watch(recipientRepositoryProvider).watchRecent(limit: 5);
});

final recipientByIdProvider =
    FutureProvider.autoDispose.family<Recipient?, String>((ref, id) {
  return ref.watch(recipientRepositoryProvider).getById(id);
});
