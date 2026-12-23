import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/extensions/date_time_extensions.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../domain/models/recipient.dart';
import '../providers/recipient_providers.dart';
import 'recipient_form_screen.dart';

/// Displays full details of a saved recipient with copy, edit, and delete actions.
class RecipientDetailScreen extends ConsumerWidget {
  const RecipientDetailScreen({required this.recipientId, super.key});

  final String recipientId;

  Future<void> _copyToClipboard(
    BuildContext context,
    String label,
    String value,
  ) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$label copied to clipboard')),
      );
    }
  }

  Future<void> _edit(BuildContext context, Recipient recipient) async {
    await Navigator.of(context).push<Recipient>(
      MaterialPageRoute(
        builder: (_) => RecipientFormScreen(initialRecipient: recipient),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Recipient recipient,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete contact?'),
        content: Text(
          'Remove "${recipient.displayName}" from your saved contacts? '
          'Past sharing history and documents will remain intact.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(recipientRepositoryProvider).deleteById(recipient.id);
      if (context.mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Deleted "${recipient.displayName}"')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipientAsync = ref.watch(recipientByIdProvider(recipientId));
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return recipientAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Contact')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => Scaffold(
        appBar: AppBar(title: const Text('Contact')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.screenPadding),
            child: AppEmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Could not load contact',
              description: 'Unable to read this contact from local storage.',
            ),
          ),
        ),
      ),
      data: (recipient) {
        if (recipient == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Contact')),
            body: const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.screenPadding),
                child: AppEmptyState(
                  icon: Icons.person_off_outlined,
                  title: 'Contact not found',
                  description: 'This saved contact has been removed.',
                ),
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Contact Details'),
            actions: [
              IconButton(
                tooltip: 'Edit contact',
                onPressed: () => _edit(context, recipient),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Delete contact',
                onPressed: () => _confirmDelete(context, ref, recipient),
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: colorScheme.error,
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: AppRadius.lgBorder,
                    border: Border.all(color: colorScheme.outline),
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 34,
                        backgroundColor: colorScheme.primaryContainer,
                        child: Text(
                          recipient.displayName.isNotEmpty
                              ? recipient.displayName[0].toUpperCase()
                              : '?',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        recipient.displayName,
                        style: theme.textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Preferred channel: ${recipient.channel.label}',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Container(
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: AppRadius.lgBorder,
                    border: Border.all(color: colorScheme.outline),
                  ),
                  child: Column(
                    children: [
                      if (recipient.hasEmail)
                        ListTile(
                          leading: Icon(
                            Icons.mail_outline_rounded,
                            color: colorScheme.primary,
                          ),
                          title: const Text('Email'),
                          subtitle: Text(recipient.email!),
                          trailing: IconButton(
                            tooltip: 'Copy email',
                            onPressed: () => _copyToClipboard(
                              context,
                              'Email',
                              recipient.email!,
                            ),
                            icon: const Icon(Icons.copy_rounded, size: 20),
                          ),
                        ),
                      if (recipient.hasEmail && recipient.hasPhone)
                        const Divider(indent: 56),
                      if (recipient.hasPhone)
                        ListTile(
                          leading: Icon(
                            Icons.phone_outlined,
                            color: colorScheme.primary,
                          ),
                          title: const Text('Phone'),
                          subtitle: Text(recipient.phone!),
                          trailing: IconButton(
                            tooltip: 'Copy phone',
                            onPressed: () => _copyToClipboard(
                              context,
                              'Phone number',
                              recipient.phone!,
                            ),
                            icon: const Icon(Icons.copy_rounded, size: 20),
                          ),
                        ),
                      if (recipient.channel == RecipientChannel.email) ...[
                        const Divider(indent: 56),
                        ListTile(
                          leading: Icon(
                            Icons.apps_rounded,
                            color: colorScheme.primary,
                          ),
                          title: const Text('Preferred email app'),
                          subtitle: Text(recipient.preferredEmailApp.label),
                        ),
                      ],
                      if (recipient.notes != null &&
                          recipient.notes!.trim().isNotEmpty) ...[
                        const Divider(indent: 56),
                        ListTile(
                          leading: Icon(
                            Icons.notes_rounded,
                            color: colorScheme.primary,
                          ),
                          title: const Text('Notes'),
                          subtitle: Text(recipient.notes!),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Container(
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: AppRadius.lgBorder,
                    border: Border.all(color: colorScheme.outline),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.check_circle_outline_rounded,
                          color: colorScheme.primary,
                        ),
                        title: const Text('Confirmed shares'),
                        trailing: Text(
                          '${recipient.shareCount}',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      const Divider(indent: 56),
                      ListTile(
                        leading: Icon(
                          Icons.history_rounded,
                          color: colorScheme.primary,
                        ),
                        title: const Text('Last shared'),
                        trailing: Text(
                          recipient.lastSharedAt?.toFriendlyDate() ?? 'Never',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

