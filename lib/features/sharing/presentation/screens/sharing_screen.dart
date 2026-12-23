import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/grouped_list_container.dart';
import '../../../recipients/presentation/providers/recipient_providers.dart';
import '../../domain/models/share_record.dart';
import '../providers/sharing_providers.dart';
import '../widgets/share_history_list_item.dart';

/// Displays local sharing activity with accurate `Prepared`, `User confirmed`,
/// and `Cancelled` statuses.
class SharingScreen extends ConsumerWidget {
  const SharingScreen({super.key});

  Future<void> _confirmRecord(WidgetRef ref, ShareRecord record) async {
    await ref.read(documentSharingServiceProvider).confirmShareCompleted(record);
    if (record.recipientId != null) {
      ref.invalidate(recipientByIdProvider(record.recipientId!));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(recentShareHistoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Sharing History')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding,
          ),
          child: historyAsync.when(
            data: (records) {
              if (records.isEmpty) {
                return const Center(
                  child: SingleChildScrollView(
                    child: AppEmptyState(
                      icon: Icons.history_rounded,
                      title: 'No sharing activity yet',
                      description:
                          'When you prepare or confirm sharing a PDF, a local record will appear here.',
                    ),
                  ),
                );
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.only(
                  top: AppSpacing.sm,
                  bottom: AppSpacing.xxl,
                ),
                child: GroupedListContainer(
                  dividerIndent: 16,
                  itemCount: records.length,
                  itemBuilder: (context, index) {
                    final record = records[index];
                    return ShareHistoryListItem(
                      record: record,
                      onOpenDocument: () => context.push(
                        '${AppRoutes.pdfViewer}?id=${record.documentId}',
                      ),
                      onConfirmNow: record.status == ShareStatus.prepared
                          ? () => _confirmRecord(ref, record)
                          : null,
                    );
                  },
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => const Center(
              child: AppEmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Could not load sharing history',
                description:
                    'Something went wrong while reading local sharing records.',
              ),
            ),
          ),
        ),
      ),
    );
  }
}
