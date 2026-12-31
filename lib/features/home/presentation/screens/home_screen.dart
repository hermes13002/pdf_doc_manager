import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/grouped_list_container.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../documents/presentation/delete_document_flow.dart';
import '../../../documents/presentation/download_document_flow.dart';
import '../../../documents/presentation/open_pdf_flow.dart';
import '../../../documents/presentation/providers/document_providers.dart';
import '../../../documents/presentation/widgets/document_list_item.dart';
import '../../../personal_profile/presentation/providers/user_profile_providers.dart';
import '../../../personal_profile/presentation/widgets/complete_profile_card.dart';
import '../../../sharing/presentation/widgets/share_document_sheet.dart';
import '../widgets/home_header.dart';
import '../widgets/open_pdf_hero_card.dart';
import '../widgets/quick_action_tile.dart';

/// Primary landing screen for GED.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentDocsAsync = ref.watch(recentDocumentsProvider);
    final isImporting = ref.watch(pdfImportControllerProvider).isLoading;
    final profile = ref.watch(userProfileProvider).value;
    final showReminder = profile?.shouldShowProfileReminder() ?? false;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.lg,
            AppSpacing.screenPadding,
            AppSpacing.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HomeHeader(firstName: profile?.firstName),
              const SizedBox(height: AppSpacing.xl),
              OpenPdfHeroCard(
                isLoading: isImporting,
                onTap: () => openPdfImportFlow(context, ref),
              ),
              if (showReminder && profile != null) ...[
                const SizedBox(height: AppSpacing.lg),
                CompleteProfileCard(
                  profile: profile,
                  onComplete: () => context.push(AppRoutes.myInfo),
                  onDismiss: () => ref
                      .read(userProfileRepositoryProvider)
                      .dismissProfileReminder(),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              const SectionHeader(title: 'Quick actions'),
              const SizedBox(height: AppSpacing.sm),
              GroupedListContainer(
                dividerIndent: 72,
                itemCount: 5,
                itemBuilder: (context, index) => switch (index) {
                  0 => QuickActionTile(
                      icon: Icons.folder_copy_outlined,
                      title: 'My Documents',
                      subtitle: 'Browse saved and signed PDFs',
                      onTap: () => context.go(AppRoutes.documents),
                    ),
                  1 => QuickActionTile(
                      icon: Icons.badge_outlined,
                      title: 'My Info',
                      subtitle: 'Save details for filling forms faster',
                      onTap: () => context.push(AppRoutes.myInfo),
                    ),
                  2 => QuickActionTile(
                      icon: Icons.people_outline_rounded,
                      title: 'Saved Contacts',
                      subtitle: 'Send quickly via WhatsApp or email',
                      onTap: () => context.go(AppRoutes.contacts),
                    ),
                  3 => QuickActionTile(
                      icon: Icons.draw_outlined,
                      title: 'My Signatures',
                      subtitle: 'Manage your saved signatures',
                      onTap: () => context.push(AppRoutes.signatures),
                    ),
                  _ => QuickActionTile(
                      icon: Icons.history_rounded,
                      title: 'Sharing History',
                      subtitle: 'View recent document sharing activity',
                      onTap: () => context.push(AppRoutes.sharing),
                    ),
                },
              ),
              const SizedBox(height: AppSpacing.xl),
              SectionHeader(
                title: 'Recently Edited',
                actionLabel: 'See all',
                onAction: () => context.go(AppRoutes.documents),
              ),
              const SizedBox(height: AppSpacing.xs),
              recentDocsAsync.when(
                data: (documents) {
                  if (documents.isEmpty) {
                    return const AppEmptyState(
                      compact: true,
                      icon: Icons.description_outlined,
                      title: 'No recent documents yet',
                      description:
                          'When you open or sign a PDF, it will appear here for quick access.',
                    );
                  }
                  return GroupedListContainer(
                    dividerIndent: 72,
                    itemCount: documents.length,
                    itemBuilder: (context, i) => DocumentListItem(
                      document: documents[i],
                      onTap: () => context.push(
                        '${AppRoutes.pdfViewer}?id=${documents[i].id}',
                      ),
                      onShare: () => showShareDocumentFlow(
                        context,
                        ref,
                        documents[i],
                      ),
                      onDownload: () => downloadDocumentFlow(
                        context,
                        documents[i],
                      ),
                      onDelete: () => confirmAndDeleteDocument(
                        context,
                        ref,
                        documents[i],
                      ),
                    ),
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, _) => AppEmptyState(
                  compact: true,
                  icon: Icons.error_outline_rounded,
                  title: 'Could not load documents',
                  description:
                      'Your local library is unavailable right now. Please try again.',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

