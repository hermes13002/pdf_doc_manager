import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_search_field.dart';
import '../../../../shared/widgets/grouped_list_container.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../sharing/presentation/widgets/share_document_sheet.dart';
import '../delete_document_flow.dart';
import '../download_document_flow.dart';
import '../open_pdf_flow.dart';
import '../providers/document_providers.dart';
import '../widgets/document_list_item.dart';

/// Document management screen prepared for Drift-backed PDF entries.
class DocumentsScreen extends ConsumerWidget {
  const DocumentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(documentSearchQueryProvider);
    final documentsAsync = ref.watch(documentsListProvider);
    final isImporting = ref.watch(pdfImportControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Documents'),
        actions: [
          IconButton(
            onPressed: () => context.push(AppRoutes.sharing),
            tooltip: 'Sharing History',
            icon: const Icon(Icons.history_rounded),
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: IconButton(
              onPressed: isImporting
                  ? null
                  : () => openPdfImportFlow(context, ref),
              tooltip: 'Open PDF',
              icon: isImporting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.2),
                    )
                  : const Icon(Icons.add_circle_outline_rounded),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.xs),
              AppSearchField(
                hintText: 'Search documents by name',
                initialValue: query,
                onChanged: (value) =>
                    ref.read(documentSearchQueryProvider.notifier).update(value),
              ),
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(
                title: query.trim().isEmpty
                    ? 'Recent documents'
                    : 'Search results',
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: documentsAsync.when(
                  data: (documents) {
                    if (documents.isEmpty) {
                      return SingleChildScrollView(
                        child: AppEmptyState(
                          icon: query.trim().isEmpty
                              ? Icons.folder_open_rounded
                              : Icons.search_off_rounded,
                          title: query.trim().isEmpty
                              ? 'Your library is empty'
                              : 'No matching documents',
                          description: query.trim().isEmpty
                              ? 'Open a PDF to save a copy here and keep track of signed versions.'
                              : 'Try searching with a different document name.',
                          actionLabel:
                              query.trim().isEmpty ? 'Open PDF' : null,
                          onAction: query.trim().isEmpty
                              ? () => openPdfImportFlow(context, ref)
                              : null,
                        ),
                      );
                    }
                    return SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                      child: GroupedListContainer(
                        dividerIndent: 72,
                        itemCount: documents.length,
                        itemBuilder: (context, index) {
                          final document = documents[index];
                          return DocumentListItem(
                            document: document,
                            onTap: () => context.push(
                              '${AppRoutes.pdfViewer}?id=${document.id}',
                            ),
                            onShare: () =>
                                showShareDocumentFlow(context, ref, document),
                            onDownload: () =>
                                downloadDocumentFlow(context, document),
                            onDelete: () => confirmAndDeleteDocument(
                              context,
                              ref,
                              document,
                            ),
                          );
                        },
                      ),
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, _) => AppEmptyState(
                    icon: Icons.error_outline_rounded,
                    title: 'Unable to load documents',
                    description:
                        'Something went wrong while reading the local database.',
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

