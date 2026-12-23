import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../documents/domain/models/document_item.dart';
import '../../../recipients/domain/models/recipient.dart';
import '../../../recipients/presentation/providers/recipient_providers.dart';
import '../../data/services/document_sharing_service.dart';
import '../../domain/models/share_record.dart';
import '../providers/sharing_providers.dart';
import 'share_confirmation_dialog.dart';

/// Opens the GED document sharing bottom sheet and, if the Android share sheet
/// handed off to an external app, shows the post-return confirmation prompt.
Future<void> showShareDocumentFlow(
  BuildContext context,
  WidgetRef ref,
  DocumentItem document,
) async {
  final result = await showModalBottomSheet<ShareLaunchResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => ShareDocumentSheet(document: document),
  );

  if (result != null && result.needsUserConfirmation && context.mounted) {
    await showShareConfirmationDialog(context, ref, result.record);
  }
}

/// Bottom sheet letting the user pick PDF version (edited vs original),
/// select an optional saved recipient (with clipboard assist), enter an
/// optional short message, and launch Android's native share sheet.
class ShareDocumentSheet extends ConsumerStatefulWidget {
  const ShareDocumentSheet({required this.document, super.key});

  final DocumentItem document;

  @override
  ConsumerState<ShareDocumentSheet> createState() => _ShareDocumentSheetState();
}

class _ShareDocumentSheetState extends ConsumerState<ShareDocumentSheet> {
  final TextEditingController _messageController = TextEditingController();
  late SharedDocumentVersion _selectedVersion;
  Recipient? _selectedRecipient;
  bool _isSharing = false;

  bool get _hasEditedCopy =>
      widget.document.editedFilePath != null &&
      widget.document.editedFilePath!.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _selectedVersion = _hasEditedCopy
        ? SharedDocumentVersion.edited
        : SharedDocumentVersion.original;
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _copyDetail(String label, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$label copied: $value')),
      );
    }
  }

  Future<void> _launchShare() async {
    if (_isSharing) {
      return;
    }
    setState(() => _isSharing = true);

    try {
      final recipient = _selectedRecipient;
      if (recipient != null && recipient.primaryDetail.trim().isNotEmpty) {
        await Clipboard.setData(
          ClipboardData(text: recipient.primaryDetail.trim()),
        );
      }

      final result =
          await ref.read(documentSharingServiceProvider).shareDocument(
                document: widget.document,
                version: _selectedVersion,
                recipient: recipient,
                message: _messageController.text,
              );

      if (mounted) {
        Navigator.of(context).pop(result);
      }
    } on AppException catch (error) {
      if (mounted) {
        setState(() => _isSharing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isSharing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not share this PDF. Please try again.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final recipientsAsync = ref.watch(recentRecipientsProvider);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.lg,
        AppSpacing.screenPadding,
        AppSpacing.lg + bottomInset,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Share "${widget.document.title}"',
                  style: theme.textTheme.titleLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                tooltip: 'Close',
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          if (_hasEditedCopy) ...[
            const SizedBox(height: AppSpacing.sm),
            Text('Document version', style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                ChoiceChip(
                  avatar: const Icon(Icons.edit_document, size: 18),
                  label: const Text('Edited (Recommended)'),
                  selected: _selectedVersion == SharedDocumentVersion.edited,
                  onSelected: (_) => setState(
                    () => _selectedVersion = SharedDocumentVersion.edited,
                  ),
                ),
                ChoiceChip(
                  avatar: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                  label: const Text('Original'),
                  selected: _selectedVersion == SharedDocumentVersion.original,
                  onSelected: (_) => setState(
                    () => _selectedVersion = SharedDocumentVersion.original,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Recipient (optional)',
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          recipientsAsync.when(
            data: (recipients) {
              if (recipients.isEmpty) {
                return Text(
                  'No saved contacts yet. You can share directly using any app on your phone.',
                  style: theme.textTheme.bodySmall,
                );
              }

              return Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  ChoiceChip(
                    label: const Text('Any app'),
                    selected: _selectedRecipient == null,
                    onSelected: (_) =>
                        setState(() => _selectedRecipient = null),
                  ),
                  for (final r in recipients)
                    ChoiceChip(
                      label: Text(r.displayName),
                      selected: _selectedRecipient?.id == r.id,
                      onSelected: (_) => setState(
                        () => _selectedRecipient =
                            _selectedRecipient?.id == r.id ? null : r,
                      ),
                    ),
                ],
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (_, _) => const SizedBox.shrink(),
          ),
          if (_selectedRecipient != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(alpha: 0.55),
                borderRadius: AppRadius.mdBorder,
                border: Border.all(color: colorScheme.outline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Android opens your chosen app with the PDF attached. '
                    'We will copy ${_selectedRecipient!.displayName}\'s '
                    'contact detail so you can paste it easily.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: [
                      if (_selectedRecipient!.hasEmail)
                        ActionChip(
                          avatar: const Icon(Icons.copy_rounded, size: 16),
                          label: Text('Copy ${_selectedRecipient!.email}'),
                          onPressed: () => _copyDetail(
                            'Email',
                            _selectedRecipient!.email!,
                          ),
                        ),
                      if (_selectedRecipient!.hasPhone)
                        ActionChip(
                          avatar: const Icon(Icons.copy_rounded, size: 16),
                          label: Text('Copy ${_selectedRecipient!.phone}'),
                          onPressed: () => _copyDetail(
                            'Phone',
                            _selectedRecipient!.phone!,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          TextField(
            controller: _messageController,
            maxLines: 2,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Short message (optional)',
              hintText: 'e.g. Please find the signed document attached.',
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          ElevatedButton.icon(
            onPressed: _isSharing ? null : _launchShare,
            icon: _isSharing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.share_rounded),
            label: Text(
              _isSharing ? 'Preparing PDF...' : 'Continue to Share',
            ),
          ),
        ],
      ),
    );
  }
}

