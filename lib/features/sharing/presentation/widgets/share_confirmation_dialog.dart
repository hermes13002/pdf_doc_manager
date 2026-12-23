import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../recipients/presentation/providers/recipient_providers.dart';
import '../../domain/models/share_record.dart';
import '../providers/sharing_providers.dart';

/// Prompts the user upon returning from an external sharing app to confirm
/// whether they completed sharing.
///
/// Dismissing the dialog leaves the record in [ShareStatus.prepared] without
/// incrementing recipient share counts.
Future<void> showShareConfirmationDialog(
  BuildContext context,
  WidgetRef ref,
  ShareRecord record,
) async {
  final docTitle = record.documentTitleSnapshot.trim().isEmpty
      ? 'this PDF'
      : '"${record.documentTitleSnapshot}"';

  final choice = await showDialog<_ConfirmationChoice>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Did you finish sharing?'),
      content: Text(
        'Android apps do not tell GED whether a message was sent. '
        'Did you complete sharing $docTitle?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Dismiss'),
        ),
        TextButton(
          onPressed: () =>
              Navigator.of(dialogContext).pop(_ConfirmationChoice.cancelled),
          child: const Text('Not sent'),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.of(dialogContext).pop(_ConfirmationChoice.confirmed),
          child: const Text('Yes, I shared it'),
        ),
      ],
    ),
  );

  if (choice == _ConfirmationChoice.confirmed) {
    await ref.read(documentSharingServiceProvider).confirmShareCompleted(record);
    if (record.recipientId != null) {
      ref.invalidate(recipientByIdProvider(record.recipientId!));
    }
  } else if (choice == _ConfirmationChoice.cancelled) {
    await ref.read(documentSharingServiceProvider).markShareCancelled(record);
  }
}

enum _ConfirmationChoice {
  confirmed,
  cancelled,
}

