import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/id_generator.dart';
import '../../domain/models/recipient.dart';
import '../../domain/utils/recipient_validator.dart';
import '../providers/recipient_providers.dart';

/// Full-screen accessible form for adding or editing a saved recipient.
class RecipientFormScreen extends ConsumerStatefulWidget {
  const RecipientFormScreen({this.initialRecipient, super.key});

  final Recipient? initialRecipient;

  @override
  ConsumerState<RecipientFormScreen> createState() =>
      _RecipientFormScreenState();
}

class _RecipientFormScreenState extends ConsumerState<RecipientFormScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _notesController;

  late RecipientChannel _channel;
  late PreferredEmailApp _preferredEmailApp;
  RecipientValidationErrors _errors = const RecipientValidationErrors();
  bool _hasSubmitted = false;
  bool _isSaving = false;

  bool get _isEditing => widget.initialRecipient != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.initialRecipient;
    _nameController = TextEditingController(text: existing?.displayName ?? '');
    _emailController = TextEditingController(text: existing?.email ?? '');
    _phoneController = TextEditingController(text: existing?.phone ?? '');
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _channel = existing?.channel ?? RecipientChannel.email;
    _preferredEmailApp = existing?.preferredEmailApp ?? PreferredEmailApp.any;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _revalidateIfSubmitted() {
    if (!_hasSubmitted) {
      return;
    }
    setState(() {
      _errors = RecipientValidator.validateAll(
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
      );
    });
  }

  Future<void> _save() async {
    final validation = RecipientValidator.validateAll(
      name: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
    );

    setState(() {
      _hasSubmitted = true;
      _errors = validation;
    });

    if (!validation.isValid || _isSaving) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      final now = DateTime.now();
      final existing = widget.initialRecipient;
      final cleanEmail = _emailController.text.trim();
      final cleanPhone = _phoneController.text.trim();

      // Auto-adjust channel sensibly if only one contact method was entered.
      var chosenChannel = _channel;
      if (chosenChannel == RecipientChannel.email &&
          cleanEmail.isEmpty &&
          cleanPhone.isNotEmpty) {
        chosenChannel = RecipientChannel.whatsapp;
      } else if (chosenChannel == RecipientChannel.whatsapp &&
          cleanPhone.isEmpty &&
          cleanEmail.isNotEmpty) {
        chosenChannel = RecipientChannel.email;
      }

      final recipient = Recipient(
        id: existing?.id ?? IdGenerator.next(),
        displayName: _nameController.text.trim(),
        channel: chosenChannel,
        email: cleanEmail.isEmpty ? null : cleanEmail,
        phone: cleanPhone.isEmpty ? null : cleanPhone,
        preferredEmailApp: _preferredEmailApp,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        isFavorite: existing?.isFavorite ?? false,
        shareCount: existing?.shareCount ?? 0,
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
        lastSharedAt: existing?.lastSharedAt,
      );

      await ref.read(recipientRepositoryProvider).save(recipient);
      if (existing != null) {
        ref.invalidate(recipientByIdProvider(existing.id));
      }

      if (mounted) {
        Navigator.of(context).pop(recipient);
      }
    } catch (error) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save contact: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Contact' : 'Add Contact'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.sm,
            AppSpacing.screenPadding,
            AppSpacing.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                onChanged: (_) => _revalidateIfSubmitted(),
                decoration: InputDecoration(
                  labelText: 'Full name *',
                  hintText: 'e.g. Maria Silva',
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                  errorText: _errors.nameError,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                onChanged: (_) => _revalidateIfSubmitted(),
                decoration: InputDecoration(
                  labelText: 'Email address',
                  hintText: 'e.g. maria@example.com',
                  prefixIcon: const Icon(Icons.mail_outline_rounded),
                  errorText: _errors.emailError,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                onChanged: (_) => _revalidateIfSubmitted(),
                decoration: InputDecoration(
                  labelText: 'Phone number',
                  hintText: 'e.g. +351 910 000 000',
                  prefixIcon: const Icon(Icons.phone_outlined),
                  errorText: _errors.phoneError,
                ),
              ),
              if (_errors.contactMissingError != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _errors.contactMissingError!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Preferred sharing channel',
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  ChoiceChip(
                    avatar: const Icon(Icons.mail_outline_rounded, size: 18),
                    label: const Text('Email'),
                    selected: _channel == RecipientChannel.email,
                    onSelected: (_) =>
                        setState(() => _channel = RecipientChannel.email),
                  ),
                  ChoiceChip(
                    avatar: const Icon(Icons.chat_rounded, size: 18),
                    label: const Text('WhatsApp'),
                    selected: _channel == RecipientChannel.whatsapp,
                    onSelected: (_) =>
                        setState(() => _channel = RecipientChannel.whatsapp),
                  ),
                  ChoiceChip(
                    avatar: const Icon(Icons.share_outlined, size: 18),
                    label: const Text('Other'),
                    selected: _channel == RecipientChannel.other,
                    onSelected: (_) =>
                        setState(() => _channel = RecipientChannel.other),
                  ),
                ],
              ),
              if (_channel == RecipientChannel.email) ...[
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Preferred email application',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final app in PreferredEmailApp.values)
                      ChoiceChip(
                        label: Text(app.label),
                        selected: _preferredEmailApp == app,
                        onSelected: (_) =>
                            setState(() => _preferredEmailApp = app),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              TextField(
                controller: _notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'e.g. Landlord or accountant',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              ElevatedButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_rounded),
                label: Text(_isEditing ? 'Save changes' : 'Save contact'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

