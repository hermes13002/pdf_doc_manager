import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../core/utils/app_logger.dart';
import '../domain/models/document_item.dart';

/// Saves a copy of [document] to a location chosen by the user on the device
/// using Android's native Save As dialog (`application/pdf`).
///
/// Prefers the edited copy when available unless [useOriginal] is true.
Future<void> downloadDocumentFlow(
  BuildContext context,
  DocumentItem document, {
  bool? useOriginal,
}) async {
  final hasEdited = document.editedFilePath != null &&
      document.editedFilePath!.trim().isNotEmpty;

  bool pickOriginal = useOriginal ?? !hasEdited;

  // If both versions exist and caller didn't specify one, let the user choose.
  if (useOriginal == null && hasEdited) {
    final choice = await _askVersionToDownload(context, document);
    if (choice == null || !context.mounted) {
      return;
    }
    pickOriginal = choice;
  }

  final sourcePath =
      pickOriginal ? document.originalFilePath : document.editedFilePath!;
  final sourceFile = File(sourcePath);

  if (!await sourceFile.exists()) {
    if (context.mounted) {
      _showSnackBar(
        context,
        pickOriginal
            ? 'The original PDF file could not be found on this device.'
            : 'The edited PDF file could not be found on this device.',
      );
    }
    return;
  }

  final fileName = _buildDownloadFileName(
    document.title,
    isEdited: !pickOriginal && hasEdited,
  );

  try {
    AppLogger.info(
      'Starting PDF download: id=${document.id}, fileName="$fileName", source="$sourcePath"',
      name: 'GED.Download',
    );

    Uri? savedUri;
    if (FilePicker.supportsSaveFileFromStream) {
      savedUri = await FilePicker.saveFileFromStream(
        fileName: fileName,
        data: sourceFile.openRead().map(
              (chunk) =>
                  chunk is Uint8List ? chunk : Uint8List.fromList(chunk),
            ),
        mimeType: 'application/pdf',
        dialogTitle: 'Save PDF',
      );
    } else {
      final bytes = await sourceFile.readAsBytes();
      savedUri = await FilePicker.saveFile(
        fileName: fileName,
        bytes: bytes,
        mimeType: 'application/pdf',
        dialogTitle: 'Save PDF',
      );
    }

    if (savedUri == null) {
      AppLogger.info('PDF download cancelled by user', name: 'GED.Download');
      return;
    }

    AppLogger.info(
      'PDF downloaded successfully: id=${document.id}, uri=$savedUri',
      name: 'GED.Download',
    );
    if (context.mounted) {
      _showSnackBar(context, 'Saved "$fileName" to your device.');
    }
  } catch (error, stackTrace) {
    AppLogger.error(
      'PDF download failed',
      error: error,
      stackTrace: stackTrace,
      name: 'GED.Download',
    );
    if (context.mounted) {
      _showSnackBar(
        context,
        'Could not save the PDF to your device. Please try again.',
      );
    }
  }
}

Future<bool?> _askVersionToDownload(
  BuildContext context,
  DocumentItem document,
) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Download PDF'),
      content: Text('Which copy of "${document.title}" would you like to save?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Original'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Edited copy'),
        ),
      ],
    ),
  );
}

String _buildDownloadFileName(String title, {required bool isEdited}) {
  final sanitized = title
      .trim()
      .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '_')
      .replaceAll(RegExp(r'\s+'), ' ');
  final base = sanitized.isEmpty ? 'Document' : sanitized;
  final stem = base.toLowerCase().endsWith('.pdf')
      ? base.substring(0, base.length - 4).trim()
      : base;
  return isEdited ? '$stem (Edited).pdf' : '$stem.pdf';
}

void _showSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}
