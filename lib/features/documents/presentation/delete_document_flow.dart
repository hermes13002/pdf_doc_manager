import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/utils/app_logger.dart';
import '../domain/models/document_item.dart';
import 'providers/document_providers.dart';

/// Prompts the user to confirm deletion, removes the Drift record (cascading
/// share history), and deletes GED's private PDF/thumbnail files on disk.
///
/// Returns `true` if the document was deleted.
Future<bool> confirmAndDeleteDocument(
  BuildContext context,
  WidgetRef ref,
  DocumentItem document,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Delete document?'),
      content: Text(
        'Remove "${document.title}" from GED? This deletes GED\'s saved copy '
        'and its sharing history. Any copy on your phone outside GED is not affected.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(dialogContext).colorScheme.error,
          ),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );

  if (confirmed != true) {
    return false;
  }

  await ref.read(documentRepositoryProvider).deleteById(document.id);

  for (final path in [
    document.originalFilePath,
    document.editedFilePath,
    document.exportedFilePath,
    document.thumbnailPath,
  ]) {
    if (path == null || path.trim().isEmpty) {
      continue;
    }
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (error) {
      AppLogger.warning(
        'Could not remove document file "$path": $error',
        name: 'GED.Documents',
      );
    }
  }

  ref.invalidate(storageUsageBytesProvider);

  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Deleted "${document.title}"')),
    );
  }
  return true;
}

