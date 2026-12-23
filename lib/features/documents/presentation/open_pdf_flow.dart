import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/app_logger.dart';
import 'providers/document_providers.dart';

/// Launches the PDF picker, imports the selected document, shows clear user
/// feedback on errors, and navigates to the PDF viewer when successful.
Future<void> openPdfImportFlow(
  BuildContext context,
  WidgetRef ref, {
  bool replaceCurrentRoute = false,
}) async {
  final isImporting = ref.read(pdfImportControllerProvider).isLoading;
  if (isImporting) {
    AppLogger.info('PDF import ignored (already in progress)', name: 'GED.Import');
    return;
  }

  try {
    AppLogger.info('Opening native PDF picker', name: 'GED.Import');
    final document =
        await ref.read(pdfImportControllerProvider.notifier).pickAndImport();
    if (document == null) {
      AppLogger.info('PDF picker cancelled by user', name: 'GED.Import');
      return;
    }
    if (!context.mounted) {
      return;
    }

    final targetRoute = '${AppRoutes.pdfViewer}?id=${document.id}';
    AppLogger.info('Navigating to $targetRoute', name: 'GED.Import');
    if (replaceCurrentRoute) {
      context.pushReplacement(targetRoute);
    } else {
      context.push(targetRoute);
    }
  } on AppException catch (error, stackTrace) {
    AppLogger.error(
      'PDF import AppException: ${error.message}',
      error: error,
      stackTrace: stackTrace,
      name: 'GED.Import',
    );
    if (!context.mounted) {
      return;
    }
    _showErrorSnackBar(context, error.message);
  } on MissingPluginException catch (error, stackTrace) {
    AppLogger.error(
      'PDF picker MissingPluginException',
      error: error,
      stackTrace: stackTrace,
      name: 'GED.Import',
    );
    if (!context.mounted) {
      return;
    }
    _showErrorSnackBar(
      context,
      'File picker plugin is not registered yet. Stop the app and do a full rebuild/run.',
    );
  } on PlatformException catch (error, stackTrace) {
    AppLogger.error(
      'PDF picker PlatformException (${error.code}): ${error.message}',
      error: error,
      stackTrace: stackTrace,
      name: 'GED.Import',
    );
    if (!context.mounted) {
      return;
    }
    final detail = error.message?.trim();
    _showErrorSnackBar(
      context,
      detail != null && detail.isNotEmpty
          ? 'Could not open file picker: $detail'
          : 'Could not open file picker (${error.code}).',
    );
  } catch (error, stackTrace) {
    AppLogger.error(
      'PDF import unexpected error',
      error: error,
      stackTrace: stackTrace,
      name: 'GED.Import',
    );
    if (!context.mounted) {
      return;
    }
    _showErrorSnackBar(
      context,
      kDebugMode
          ? 'Could not open PDF: $error'
          : 'Could not open that PDF. Please try another file.',
    );
  }
}

void _showErrorSnackBar(BuildContext context, String message) {
  final colorScheme = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      backgroundColor: colorScheme.error,
      content: Text(
        message,
        style: TextStyle(color: colorScheme.onError),
      ),
    ),
  );
}
