import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/extensions/date_time_extensions.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/grouped_list_container.dart';
import '../providers/signature_providers.dart';
import '../widgets/signature_draw_sheet.dart';

/// Saved signatures library supporting finger-drawn and imported PNG/JPEG images.
class SignaturesScreen extends ConsumerWidget {
  const SignaturesScreen({super.key});

  Future<void> _importImage(BuildContext context, WidgetRef ref) async {
    try {
      final saved = await ref
          .read(signatureStorageServiceProvider)
          .pickAndImportSignature();
      if (saved != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved "${saved.label}"')),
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

    return Scaffold(
      appBar: AppBar(title: const Text('My Signatures')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => showSignatureDrawSheet(context),
                      icon: const Icon(Icons.draw_rounded, size: 18),
                      label: const Text('Draw'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _importImage(context, ref),
                      icon: const Icon(Icons.image_outlined, size: 18),
                      label: const Text('Import'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Expanded(
                child: signaturesAsync.when(
                  data: (signatures) {
                    if (signatures.isEmpty) {
                      return SingleChildScrollView(
                        child: AppEmptyState(
                          icon: Icons.draw_outlined,
                          title: 'No saved signatures yet',
                          description:
                              'Draw a signature with your finger or import a PNG/JPEG image to reuse on any PDF.',
                          actionLabel: 'Draw signature',
                          onAction: () => showSignatureDrawSheet(context),
                        ),
                      );
                    }

                    return SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                      child: GroupedListContainer(
                        dividerIndent: 16,
                        itemCount: signatures.length,
                        itemBuilder: (context, index) {
                          final sig = signatures[index];
                          final file = File(sig.imagePath);

                          return Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Row(
                              children: [
                                Container(
                                  width: 108,
                                  height: 60,
                                  padding: const EdgeInsets.all(AppSpacing.xs),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: AppRadius.smBorder,
                                    border:
                                        Border.all(color: colorScheme.outline),
                                  ),
                                  child: Image.file(
                                    file,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, _, _) => Icon(
                                      Icons.broken_image_outlined,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        sig.label,
                                        style: theme.textTheme.titleMedium,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        sig.updatedAt.toFriendlyDate(),
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Delete signature',
                                  onPressed: () => ref
                                      .read(signatureStorageServiceProvider)
                                      .deleteSignature(sig),
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    color: colorScheme.error,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, _) => const AppEmptyState(
                    icon: Icons.error_outline_rounded,
                    title: 'Could not load signatures',
                    description:
                        'Something went wrong while reading saved signatures.',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
