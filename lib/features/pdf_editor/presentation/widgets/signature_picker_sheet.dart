import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../signatures/domain/models/saved_signature.dart';
import '../../../signatures/presentation/providers/signature_providers.dart';
import '../../../signatures/presentation/widgets/signature_draw_sheet.dart';

/// Result selected from [showSignaturePickerSheet].
class PickedSignatureResult {
  const PickedSignatureResult({
    required this.signature,
    required this.isImported,
  });

  final SavedSignature signature;
  final bool isImported;
}

/// Modal bottom sheet allowing the user to pick a saved signature, draw a new
/// one, or import a PNG/JPEG image.
Future<PickedSignatureResult?> showSignaturePickerSheet(BuildContext context) {
  return showModalBottomSheet<PickedSignatureResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const _SignaturePickerSheet(),
  );
}

class _SignaturePickerSheet extends ConsumerWidget {
  const _SignaturePickerSheet();

  Future<void> _drawNew(BuildContext context) async {
    final created = await showSignatureDrawSheet(context);
    if (created != null && context.mounted) {
      Navigator.of(context).pop(
        PickedSignatureResult(signature: created, isImported: false),
      );
    }
  }

  Future<void> _importImage(BuildContext context, WidgetRef ref) async {
    try {
      final imported = await ref
          .read(signatureStorageServiceProvider)
          .pickAndImportSignature();
      if (imported != null && context.mounted) {
        Navigator.of(context).pop(
          PickedSignatureResult(signature: imported, isImported: true),
        );
      }
    } on AppException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not import that signature image.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signaturesAsync = ref.watch(savedSignaturesProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Insert signature', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _drawNew(context),
                  icon: const Icon(Icons.draw_rounded, size: 18),
                  label: const Text('Draw new'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _importImage(context, ref),
                  icon: const Icon(Icons.image_outlined, size: 18),
                  label: const Text('Import image'),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Saved signatures', style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 260),
            child: signaturesAsync.when(
              data: (signatures) {
                if (signatures.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                    child: Text(
                      'No saved signatures yet. Draw one or import an image above.',
                      style: theme.textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  itemCount: signatures.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.xs),
                  itemBuilder: (context, index) {
                    final sig = signatures[index];
                    return Material(
                      color: colorScheme.surface,
                      borderRadius: AppRadius.mdBorder,
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => Navigator.of(context).pop(
                          PickedSignatureResult(
                            signature: sig,
                            isImported: false,
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            borderRadius: AppRadius.mdBorder,
                            border: Border.all(color: colorScheme.outline),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 88,
                                height: 48,
                                color: Colors.white,
                                padding: const EdgeInsets.all(4),
                                child: Image.file(
                                  File(sig.imagePath),
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) => const Icon(
                                    Icons.broken_image_outlined,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Text(
                                  sig.label,
                                  style: theme.textTheme.titleSmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Icon(
                                Icons.add_circle_outline_rounded,
                                color: colorScheme.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const Text('Could not load saved signatures.'),
            ),
          ),
        ],
      ),
    );
  }
}

