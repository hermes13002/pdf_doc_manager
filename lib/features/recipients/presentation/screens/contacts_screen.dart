import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_search_field.dart';
import '../../../../shared/widgets/grouped_list_container.dart';
import '../../domain/models/recipient.dart';
import '../providers/recipient_providers.dart';
import '../widgets/recipient_list_item.dart';
import 'recipient_detail_screen.dart';
import 'recipient_form_screen.dart';

/// Saved recipients management screen with search, sort, add, and detail flows.
class ContactsScreen extends ConsumerWidget {
  const ContactsScreen({super.key});

  Future<void> _openAddRecipient(BuildContext context) async {
    final created = await Navigator.of(context).push<Recipient>(
      MaterialPageRoute(
        builder: (_) => const RecipientFormScreen(),
      ),
    );
    if (created != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved "${created.displayName}"')),
      );
    }
  }

  Future<void> _openRecipientDetail(
    BuildContext context,
    Recipient recipient,
  ) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => RecipientDetailScreen(recipientId: recipient.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(recipientSearchQueryProvider);
    final sortOrder = ref.watch(recipientSortOrderProvider);
    final recipientsAsync = ref.watch(recipientsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contacts'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: TextButton.icon(
              onPressed: () => _openAddRecipient(context),
              icon: const Icon(Icons.person_add_alt_1_rounded, size: 20),
              label: const Text('Add'),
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
                hintText: 'Search by name, email, or phone',
                initialValue: query,
                onChanged: (value) =>
                    ref.read(recipientSearchQueryProvider.notifier).update(value),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Sort by:',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  ChoiceChip(
                    label: const Text('Name'),
                    selected: sortOrder == RecipientSortOrder.name,
                    onSelected: (_) => ref
                        .read(recipientSortOrderProvider.notifier)
                        .update(RecipientSortOrder.name),
                  ),
                  ChoiceChip(
                    label: const Text('Recently used'),
                    selected: sortOrder == RecipientSortOrder.recentlyUsed,
                    onSelected: (_) => ref
                        .read(recipientSortOrderProvider.notifier)
                        .update(RecipientSortOrder.recentlyUsed),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: recipientsAsync.when(
                  data: (recipients) {
                    if (recipients.isEmpty) {
                      return SingleChildScrollView(
                        child: AppEmptyState(
                          icon: query.trim().isEmpty
                              ? Icons.contacts_outlined
                              : Icons.search_off_rounded,
                          title: query.trim().isEmpty
                              ? 'No saved contacts yet'
                              : 'No matching contacts',
                          description: query.trim().isEmpty
                              ? 'Save people you regularly send signed PDFs to by email or WhatsApp.'
                              : 'Try searching with a different name or contact detail.',
                          actionLabel:
                              query.trim().isEmpty ? 'Add recipient' : null,
                          onAction: query.trim().isEmpty
                              ? () => _openAddRecipient(context)
                              : null,
                        ),
                      );
                    }
                    return SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                      child: GroupedListContainer(
                        dividerIndent: 72,
                        itemCount: recipients.length,
                        itemBuilder: (context, index) {
                          final recipient = recipients[index];
                          return RecipientListItem(
                            recipient: recipient,
                            onTap: () =>
                                _openRecipientDetail(context, recipient),
                          );
                        },
                      ),
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, _) => const AppEmptyState(
                    icon: Icons.error_outline_rounded,
                    title: 'Unable to load contacts',
                    description:
                        'Something went wrong while reading saved recipients.',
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
