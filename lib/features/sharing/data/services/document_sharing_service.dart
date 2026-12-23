import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../../core/errors/app_exception.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/utils/id_generator.dart';
import '../../../documents/domain/models/document_item.dart';
import '../../../recipients/domain/models/recipient.dart';
import '../../../recipients/domain/repositories/recipient_repository.dart';
import '../../domain/models/share_record.dart';
import '../../domain/repositories/share_history_repository.dart';
import '../../domain/services/platform_share_launcher.dart';

/// Result returned when [DocumentSharingService.shareDocument] finishes
/// interacting with Android's native share sheet.
class ShareLaunchResult {
  const ShareLaunchResult({
    required this.record,
    required this.needsUserConfirmation,
  });

  final ShareRecord record;

  /// `true` when the OS chooser handed off to an external app, so the UI should
  /// ask the user whether they completed the sharing action.
  final bool needsUserConfirmation;
}

/// Coordinates PDF file validation, clean filename staging, native sharing via
/// [PlatformShareLauncher], and accurate sharing history / recipient stats.
class DocumentSharingService {
  DocumentSharingService({
    required this._storageService,
    required this._shareHistoryRepository,
    required this._recipientRepository,
    required this._shareLauncher,
    DateTime Function()? clock,
    String Function()? idGenerator,
  })  : _clock = clock ?? DateTime.now,
        _idGenerator = idGenerator ?? IdGenerator.next;

  static const String pdfMimeType = 'application/pdf';

  final LocalStorageService _storageService;
  final ShareHistoryRepository _shareHistoryRepository;
  final RecipientRepository _recipientRepository;
  final PlatformShareLauncher _shareLauncher;
  final DateTime Function() _clock;
  final String Function() _idGenerator;

  /// Default version to share for [document]: edited copy when available,
  /// otherwise the original.
  SharedDocumentVersion defaultVersionFor(DocumentItem document) {
    final hasEdited = document.editedFilePath != null &&
        document.editedFilePath!.trim().isNotEmpty;
    return hasEdited
        ? SharedDocumentVersion.edited
        : SharedDocumentVersion.original;
  }

  /// Builds a clean, human-readable `.pdf` filename for receiving apps.
  String buildDisplayFileName(
    DocumentItem document,
    SharedDocumentVersion version,
  ) {
    final sanitized = document.title
        .trim()
        .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '_')
        .replaceAll(RegExp(r'\s+'), ' ');
    final base = sanitized.isEmpty ? 'Document' : sanitized;
    final stem = base.toLowerCase().endsWith('.pdf')
        ? base.substring(0, base.length - 4).trim()
        : base;

    if (version == SharedDocumentVersion.edited &&
        document.editedFilePath != null) {
      return '$stem (Edited).pdf';
    }
    return '$stem.pdf';
  }

  /// Validates the chosen PDF version, stages a clean named copy so every
  /// Android destination app sees a readable filename, records a `Prepared`
  /// history entry, and invokes the native share sheet.
  Future<ShareLaunchResult> shareDocument({
    required DocumentItem document,
    SharedDocumentVersion? version,
    Recipient? recipient,
    ShareChannel? channelOverride,
    String? message,
  }) async {
    final chosenVersion = version ?? defaultVersionFor(document);
    final sourcePath = _resolveFilePath(document, chosenVersion);
    final sourceFile = File(sourcePath);

    if (!await sourceFile.exists()) {
      throw StorageException(
        chosenVersion == SharedDocumentVersion.edited
            ? 'The edited PDF file could not be found on this device.'
            : 'The original PDF file could not be found on this device.',
      );
    }

    final length = await sourceFile.length();
    if (length <= 0) {
      throw const StorageException('The PDF file is empty and cannot be shared.');
    }

    final displayFileName = buildDisplayFileName(document, chosenVersion);
    final dirs = await _storageService.initialize();
    final shareStagingDir = Directory(p.join(dirs.temp.path, 'share'));
    if (!await shareStagingDir.exists()) {
      await shareStagingDir.create(recursive: true);
    }
    final stagedFile = File(p.join(shareStagingDir.path, displayFileName));
    await sourceFile.copy(stagedFile.path);

    final channel = channelOverride ??
        (recipient != null
            ? _mapRecipientChannel(recipient.channel)
            : ShareChannel.other);
    final recipientSnapshot = recipient != null
        ? _formatRecipientSnapshot(recipient)
        : 'Android share sheet';

    final now = _clock();
    final record = ShareRecord(
      id: _idGenerator(),
      documentId: document.id,
      recipientId: recipient?.id,
      channel: channel,
      recipientSnapshot: recipientSnapshot,
      documentTitleSnapshot: document.title,
      documentVersion: chosenVersion,
      status: ShareStatus.prepared,
      sharedFilePath: sourcePath,
      sharedAt: now,
    );

    await _shareHistoryRepository.record(record);
    AppLogger.info(
      'Prepared PDF share: id=${record.id}, doc="${document.title}", '
      'version=${chosenVersion.storageKey}, fileName="$displayFileName"',
      name: 'GED.Share',
    );

    try {
      final outcome = await _shareLauncher.sharePdf(
        PlatformShareRequest(
          filePath: stagedFile.path,
          fileName: displayFileName,
          mimeType: pdfMimeType,
          subject: document.title,
          text: message,
        ),
      );

      switch (outcome) {
        case PlatformShareOutcome.dismissed:
          await _shareHistoryRepository.updateStatus(
            id: record.id,
            status: ShareStatus.cancelled,
          );
          AppLogger.info(
            'Share sheet dismissed by user: id=${record.id}',
            name: 'GED.Share',
          );
          return ShareLaunchResult(
            record: record.copyWith(status: ShareStatus.cancelled),
            needsUserConfirmation: false,
          );
        case PlatformShareOutcome.unavailable:
          await _shareHistoryRepository.updateStatus(
            id: record.id,
            status: ShareStatus.cancelled,
          );
          throw const StorageException(
            'Sharing is not available on this device.',
          );
        case PlatformShareOutcome.launchedOrCompleted:
          return ShareLaunchResult(
            record: record,
            needsUserConfirmation: true,
          );
      }
    } catch (error, stackTrace) {
      AppLogger.error(
        'Error launching native PDF share',
        error: error,
        stackTrace: stackTrace,
        name: 'GED.Share',
      );
      await _shareHistoryRepository.updateStatus(
        id: record.id,
        status: ShareStatus.cancelled,
      );
      if (error is AppException) {
        rethrow;
      }
      throw StorageException(
        'Could not open the Android share sheet.',
        cause: error,
      );
    }
  }

  /// Marks [record] as `User confirmed` and updates the recipient's
  /// `shareCount` and `lastSharedAt` when a saved recipient was used.
  Future<ShareRecord> confirmShareCompleted(ShareRecord record) async {
    final now = _clock();
    await _shareHistoryRepository.updateStatus(
      id: record.id,
      status: ShareStatus.userConfirmed,
      confirmedAt: now,
    );

    final recipientId = record.recipientId;
    if (recipientId != null) {
      await _recipientRepository.recordConfirmedShare(recipientId, now);
    }

    AppLogger.info(
      'User confirmed share completion: id=${record.id}, recipientId=$recipientId',
      name: 'GED.Share',
    );
    return record.copyWith(
      status: ShareStatus.userConfirmed,
      confirmedAt: now,
    );
  }

  /// Marks [record] as `Cancelled` without incrementing recipient share counts.
  Future<ShareRecord> markShareCancelled(ShareRecord record) async {
    await _shareHistoryRepository.updateStatus(
      id: record.id,
      status: ShareStatus.cancelled,
    );
    AppLogger.info(
      'User marked share cancelled: id=${record.id}',
      name: 'GED.Share',
    );
    return record.copyWith(status: ShareStatus.cancelled);
  }

  String _resolveFilePath(
    DocumentItem document,
    SharedDocumentVersion version,
  ) {
    if (version == SharedDocumentVersion.edited) {
      final edited = document.editedFilePath;
      if (edited == null || edited.trim().isEmpty) {
        throw const StorageException(
          'This document does not have an edited version yet.',
        );
      }
      return edited;
    }
    return document.originalFilePath;
  }

  ShareChannel _mapRecipientChannel(RecipientChannel channel) {
    return switch (channel) {
      RecipientChannel.email => ShareChannel.email,
      RecipientChannel.whatsapp => ShareChannel.whatsapp,
      RecipientChannel.other => ShareChannel.other,
    };
  }

  String _formatRecipientSnapshot(Recipient recipient) {
    final detail = recipient.primaryDetail.trim();
    if (detail.isEmpty) {
      return recipient.displayName;
    }
    return '${recipient.displayName} ($detail)';
  }
}

