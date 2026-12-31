import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/id_generator.dart';
import '../../../settings/presentation/widgets/settings_section_card.dart';
import '../../domain/models/user_profile.dart';
import '../providers/user_profile_providers.dart';

/// Local, offline-only personal information profile screen for smart autofill
/// and one-tap PDF insertion, including user-defined custom fields.
class MyInfoScreen extends ConsumerStatefulWidget {
  const MyInfoScreen({super.key});

  @override
  ConsumerState<MyInfoScreen> createState() => _MyInfoScreenState();
}

class _MyInfoScreenState extends ConsumerState<MyInfoScreen> {
  static final DateFormat _dobFormat = DateFormat('MMM d, y');

  final _firstNameCtrl = TextEditingController();
  final _middleNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _fullNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _streetCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _postalCtrl = TextEditingController();
  final _countryCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();

  List<CustomProfileField> _customFields = const [];
  String? _gender;
  bool _autofillEnabled = true;
  bool _onboardingCompleted = true;
  DateTime? _reminderDismissedAt;
  bool _isLoaded = false;
  bool _isSaving = false;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _loadInitialProfile();
  }

  Future<void> _loadInitialProfile() async {
    final profile = await ref.read(userProfileRepositoryProvider).getProfile();
    if (!mounted) {
      return;
    }
    _applyProfileToControllers(profile);
    setState(() {
      _isLoaded = true;
      _hasChanges = false;
    });
  }

  void _applyProfileToControllers(UserProfile profile) {
    _firstNameCtrl.text = profile.firstName ?? '';
    _middleNameCtrl.text = profile.middleName ?? '';
    _lastNameCtrl.text = profile.lastName ?? '';
    _fullNameCtrl.text = profile.fullName ?? '';
    _emailCtrl.text = profile.email ?? '';
    _phoneCtrl.text = profile.phone ?? '';
    _streetCtrl.text = profile.streetAddress ?? '';
    _cityCtrl.text = profile.city ?? '';
    _stateCtrl.text = profile.stateRegion ?? '';
    _postalCtrl.text = profile.postalCode ?? '';
    _countryCtrl.text = profile.country ?? '';
    _dobCtrl.text = profile.dateOfBirth ?? '';
    _gender = profile.gender;
    _customFields = List<CustomProfileField>.from(profile.customFields);
    _autofillEnabled = profile.autofillEnabled;
    _onboardingCompleted = profile.onboardingCompleted;
    _reminderDismissedAt = profile.reminderDismissedAt;
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _middleNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _fullNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _streetCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _postalCtrl.dispose();
    _countryCtrl.dispose();
    _dobCtrl.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_hasChanges) {
      setState(() => _hasChanges = true);
    }
  }

  Future<void> _pickDob() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1995, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) {
      _dobCtrl.text = _dobFormat.format(picked);
      _markDirty();
    }
  }

  Future<void> _save() async {
    if (_isSaving) {
      return;
    }
    setState(() => _isSaving = true);

    final profile = UserProfile(
      firstName: _firstNameCtrl.text,
      middleName: _middleNameCtrl.text,
      lastName: _lastNameCtrl.text,
      fullName: _fullNameCtrl.text,
      email: _emailCtrl.text,
      phone: _phoneCtrl.text,
      streetAddress: _streetCtrl.text,
      city: _cityCtrl.text,
      stateRegion: _stateCtrl.text,
      postalCode: _postalCtrl.text,
      country: _countryCtrl.text,
      dateOfBirth: _dobCtrl.text,
      gender: _gender,
      customFields: _customFields,
      autofillEnabled: _autofillEnabled,
      onboardingCompleted: _onboardingCompleted,
      reminderDismissedAt: _reminderDismissedAt,
    );

    try {
      await ref.read(userProfileRepositoryProvider).saveProfile(profile);
      if (!mounted) {
        return;
      }
      setState(() {
        _isSaving = false;
        _hasChanges = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          duration: Duration(seconds: 2),
          content: Text('Personal info saved on this device.'),
        ),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save your personal info. Please try again.'),
        ),
      );
    }
  }

  Future<void> _addOrEditCustomField({CustomProfileField? existing}) async {
    final result = await showDialog<CustomProfileField>(
      context: context,
      builder: (context) => _CustomFieldDialog(existing: existing),
    );
    if (result == null || !mounted) {
      return;
    }
    setState(() {
      if (existing == null) {
        _customFields = [..._customFields, result];
      } else {
        _customFields = [
          for (final item in _customFields)
            if (item.id == existing.id) result else item,
        ];
      }
      _hasChanges = true;
    });
  }

  void _deleteCustomField(String id) {
    setState(() {
      _customFields = _customFields.where((f) => f.id != id).toList();
      _hasChanges = true;
    });
  }

  Future<void> _confirmClearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all saved info?'),
        content: const Text(
          'This removes your saved name, contact details, address, and custom fields from this device. Your PDFs and signatures will not be affected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) {
      return;
    }

    await ref.read(userProfileRepositoryProvider).clearProfile();
    if (!mounted) {
      return;
    }
    _applyProfileToControllers(
      const UserProfile(onboardingCompleted: true),
    );
    setState(() => _hasChanges = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Personal info cleared.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Info'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: FilledButton(
              onPressed: _isLoaded && !_isSaving ? _save : null,
              child: _isSaving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(_hasChanges ? 'Save*' : 'Save'),
            ),
          ),
        ],
      ),
      body: !_isLoaded
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenPadding,
                  AppSpacing.sm,
                  AppSpacing.screenPadding,
                  AppSpacing.xxl,
                ),
                children: [
                  SettingsSectionCard(
                    title: 'Autofill & Privacy',
                    children: [
                      SwitchListTile(
                        secondary: Icon(
                          Icons.person_outline_rounded,
                          color: colorScheme.primary,
                        ),
                        title: const Text('Suggest saved details on forms'),
                        subtitle: const Text(
                          'Show matching details when filling PDF forms. Nothing is filled without your confirmation.',
                        ),
                        value: _autofillEnabled,
                        onChanged: (value) {
                          setState(() {
                            _autofillEnabled = value;
                            _hasChanges = true;
                          });
                        },
                      ),
                      ListTile(
                        leading: Icon(
                          Icons.lock_outline_rounded,
                          color: colorScheme.primary,
                        ),
                        title: const Text('Stored locally only'),
                        subtitle: const Text(
                          'Keep this limited to everyday contact info. Avoid saving passwords, ID numbers, or bank details.',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  SettingsSectionCard(
                    title: 'Name',
                    children: [
                      _ProfileFieldPadding(
                        child: Column(
                          children: [
                            TextField(
                              controller: _firstNameCtrl,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'First name',
                              ),
                              onChanged: (_) => _markDirty(),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            TextField(
                              controller: _middleNameCtrl,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Middle name (optional)',
                              ),
                              onChanged: (_) => _markDirty(),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            TextField(
                              controller: _lastNameCtrl,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Last name',
                              ),
                              onChanged: (_) => _markDirty(),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            TextField(
                              controller: _fullNameCtrl,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Full name (optional)',
                                helperText:
                                    'Defaults to First + Middle + Last if left blank.',
                              ),
                              onChanged: (_) => _markDirty(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  SettingsSectionCard(
                    title: 'Contact & Birth Date',
                    children: [
                      _ProfileFieldPadding(
                        child: Column(
                          children: [
                            TextField(
                              controller: _emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Email address',
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                              onChanged: (_) => _markDirty(),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            TextField(
                              controller: _phoneCtrl,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'Phone number',
                                prefixIcon: Icon(Icons.phone_outlined),
                              ),
                              onChanged: (_) => _markDirty(),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            TextField(
                              controller: _dobCtrl,
                              decoration: InputDecoration(
                                labelText: 'Date of birth (optional)',
                                prefixIcon: const Icon(Icons.cake_outlined),
                                suffixIcon: IconButton(
                                  tooltip: 'Pick date',
                                  onPressed: _pickDob,
                                  icon: const Icon(Icons.calendar_month_outlined),
                                ),
                              ),
                              onChanged: (_) => _markDirty(),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Gender (optional)',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Wrap(
                                spacing: AppSpacing.xs,
                                runSpacing: AppSpacing.xs,
                                children: [
                                  for (final option in UserProfile.genderOptions)
                                    ChoiceChip(
                                      label: Text(option),
                                      selected: _gender == option,
                                      onSelected: (selected) {
                                        setState(() {
                                          _gender = selected ? option : null;
                                          _hasChanges = true;
                                        });
                                      },
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  SettingsSectionCard(
                    title: 'Residential Address',
                    children: [
                      _ProfileFieldPadding(
                        child: Column(
                          children: [
                            TextField(
                              controller: _streetCtrl,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Street address',
                              ),
                              onChanged: (_) => _markDirty(),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _cityCtrl,
                                    textCapitalization: TextCapitalization.words,
                                    decoration: const InputDecoration(
                                      labelText: 'City',
                                    ),
                                    onChanged: (_) => _markDirty(),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: TextField(
                                    controller: _stateCtrl,
                                    textCapitalization: TextCapitalization.words,
                                    decoration: const InputDecoration(
                                      labelText: 'State / Region',
                                    ),
                                    onChanged: (_) => _markDirty(),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _postalCtrl,
                                    decoration: const InputDecoration(
                                      labelText: 'Postal / ZIP code',
                                    ),
                                    onChanged: (_) => _markDirty(),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: TextField(
                                    controller: _countryCtrl,
                                    textCapitalization: TextCapitalization.words,
                                    decoration: const InputDecoration(
                                      labelText: 'Country',
                                    ),
                                    onChanged: (_) => _markDirty(),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  SettingsSectionCard(
                    title: 'Custom Fields',
                    children: [
                      if (_customFields.isEmpty)
                        ListTile(
                          leading: Icon(
                            Icons.bookmark_add_outlined,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          title: const Text('Add your own reusable fields'),
                          subtitle: const Text(
                            'Examples: Company, Job Title, Nationality, Student ID.',
                          ),
                        )
                      else
                        for (final field in _customFields)
                          ListTile(
                            leading: Icon(
                              Icons.bookmark_outline_rounded,
                              color: colorScheme.primary,
                            ),
                            title: Text(field.label),
                            subtitle: Text(field.value),
                            onTap: () => _addOrEditCustomField(existing: field),
                            trailing: IconButton(
                              tooltip: 'Remove field',
                              onPressed: () => _deleteCustomField(field.id),
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                color: colorScheme.error,
                              ),
                            ),
                          ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.xs,
                          AppSpacing.md,
                          AppSpacing.md,
                        ),
                        child: OutlinedButton.icon(
                          onPressed: () => _addOrEditCustomField(),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Add custom field'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  TextButton.icon(
                    onPressed: _confirmClearAll,
                    icon: Icon(Icons.delete_sweep_outlined,
                        color: colorScheme.error),
                    label: Text(
                      'Clear all saved info',
                      style: TextStyle(color: colorScheme.error),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Custom field labels automatically match PDF fields with the same label.',
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
    );
  }
}

class _ProfileFieldPadding extends StatelessWidget {
  const _ProfileFieldPadding({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: child,
    );
  }
}

class _CustomFieldDialog extends StatefulWidget {
  const _CustomFieldDialog({this.existing});

  final CustomProfileField? existing;

  @override
  State<_CustomFieldDialog> createState() => _CustomFieldDialogState();
}

class _CustomFieldDialogState extends State<_CustomFieldDialog> {
  late final TextEditingController _labelCtrl;
  late final TextEditingController _valueCtrl;

  @override
  void initState() {
    super.initState();
    _labelCtrl = TextEditingController(text: widget.existing?.label ?? '');
    _valueCtrl = TextEditingController(text: widget.existing?.value ?? '');
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _valueCtrl.dispose();
    super.dispose();
  }

  bool get _canSave =>
      _labelCtrl.text.trim().isNotEmpty && _valueCtrl.text.trim().isNotEmpty;

  void _submit() {
    if (!_canSave) {
      return;
    }
    Navigator.of(context).pop(
      CustomProfileField(
        id: widget.existing?.id ?? IdGenerator.next(),
        label: _labelCtrl.text.trim(),
        value: _valueCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.existing == null ? 'Add custom field' : 'Edit custom field',
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _labelCtrl,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Field label',
              hintText: 'e.g. Company, Job Title, Nationality',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _valueCtrl,
            decoration: const InputDecoration(
              labelText: 'Saved value',
              hintText: 'Value to suggest or insert',
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _canSave ? _submit : null,
          child: Text(widget.existing == null ? 'Add' : 'Update'),
        ),
      ],
    );
  }
}
