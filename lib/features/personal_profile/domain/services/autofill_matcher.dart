import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';

/// A suggested value matched from the user's local [UserProfile].
@immutable
class AutofillSuggestion {
  const AutofillSuggestion({
    required this.profileKey,
    required this.profileLabel,
    required this.value,
    this.isCustom = false,
  });

  final String profileKey;
  final String profileLabel;
  final String value;
  final bool isCustom;
}

/// Offline, conservative label matcher that maps detected PDF form fields to
/// the user's saved [UserProfile] without ever guessing on ambiguous or
/// third-party fields (e.g., "Referee Name", "Employer Phone").
abstract final class AutofillMatcher {
  /// Terms indicating a field belongs to *someone else* or is too sensitive to
  /// autofill automatically.
  static const List<String> _blockedContextTokens = [
    'referee',
    'reference',
    'employer',
    'emergency',
    'guardian',
    'parent',
    'mother',
    'father',
    'spouse',
    'partner',
    'witness',
    'landlord',
    'next of kin',
    'beneficiary',
    'doctor',
    'physician',
    'manager',
    'supervisor',
    'agent',
    'guarantor',
    'representative',
    'company phone',
    'company email',
    'company address',
    'work address',
    'office address',
    'billing',
    'shipping',
    'recipient',
    'payee',
    'sender',
    'password',
    'passcode',
    'pin',
    'ssn',
    'social security',
    'nin',
    'tax id',
    'tin',
    'passport',
    'license',
    'licence',
    'account number',
    'routing',
    'iban',
    'card number',
    'cvv',
    'bank',
  ];

  /// Attempts to find a confident match in [profile] for a form field with
  /// [label] and optional [rawFieldName]. Returns `null` if autofill is disabled,
  /// the field is ambiguous/blocked, or no saved value exists.
  static AutofillSuggestion? match({
    required UserProfile profile,
    required String label,
    String? rawFieldName,
    bool isDateField = false,
  }) {
    if (!profile.autofillEnabled || profile.isEmpty) {
      return null;
    }

    final candidates = <String>[
      _normalize(label),
      if (rawFieldName != null && rawFieldName.trim().isNotEmpty)
        _normalize(rawFieldName),
    ].where((s) => s.isNotEmpty).toList();

    if (candidates.isEmpty) {
      return null;
    }

    // Hard-block any third-party or sensitive field context.
    for (final text in candidates) {
      if (_isBlocked(text)) {
        return null;
      }
    }

    // Check custom fields first so user-defined exact labels win.
    for (final custom in profile.customFields) {
      final customLabel = _normalize(custom.label);
      final customValue = custom.value.trim();
      if (customLabel.isEmpty || customValue.isEmpty) {
        continue;
      }
      for (final text in candidates) {
        if (text == customLabel || _containsWholePhrase(text, customLabel)) {
          return AutofillSuggestion(
            profileKey: 'custom:${custom.id}',
            profileLabel: custom.label.trim(),
            value: customValue,
            isCustom: true,
          );
        }
      }
    }

    // Core field matching in priority order (specific before generic).
    for (final text in candidates) {
      final result = _matchCoreField(
        profile: profile,
        normalized: text,
        isDateField: isDateField,
      );
      if (result != null) {
        return result;
      }
    }

    return null;
  }

  static AutofillSuggestion? _matchCoreField({
    required UserProfile profile,
    required String normalized,
    required bool isDateField,
  }) {
    AutofillSuggestion? make(String key, String label, String? raw) {
      final value = raw?.trim();
      if (value == null || value.isEmpty) {
        return null;
      }
      return AutofillSuggestion(
        profileKey: key,
        profileLabel: label,
        value: value,
      );
    }

    // Date of birth (must check before generic date or name checks).
    if (_matchesAny(normalized, const [
      'date of birth',
      'birth date',
      'birthdate',
      'dob',
      'd o b',
      'born on',
      'birthday',
    ])) {
      return make('date_of_birth', 'Date of birth', profile.dateOfBirth);
    }

    // If the field is specifically a date field, never suggest non-DOB fields.
    if (isDateField) {
      return null;
    }

    // Email
    if (_matchesAny(normalized, const [
      'email',
      'e mail',
      'email address',
      'e mail address',
    ])) {
      return make('email', 'Email address', profile.email);
    }

    // Phone / Mobile / Tel
    if (_matchesAny(normalized, const [
      'phone',
      'phone number',
      'phone no',
      'telephone',
      'tel',
      'tel no',
      'mobile',
      'mobile number',
      'mobile no',
      'cell',
      'cell phone',
      'cell number',
      'contact number',
      'contact no',
      'whatsapp',
      'whatsapp number',
    ])) {
      return make('phone', 'Phone number', profile.phone);
    }

    // Gender
    if (_matchesAny(normalized, const [
      'gender',
      'sex',
    ])) {
      return make('gender', 'Gender', profile.gender);
    }

    // Name parts (check specific parts before generic "name").
    if (_matchesAny(normalized, const [
      'first name',
      'firstname',
      'given name',
      'forename',
    ])) {
      return make('first_name', 'First name', profile.firstName);
    }

    if (_matchesAny(normalized, const [
      'middle name',
      'middlename',
      'other name',
      'other names',
    ])) {
      return make('middle_name', 'Middle name', profile.middleName);
    }

    if (_matchesAny(normalized, const [
      'last name',
      'lastname',
      'surname',
      'family name',
    ])) {
      return make('last_name', 'Last name', profile.lastName);
    }

    if (_matchesAny(normalized, const [
      'full name',
      'fullname',
      'your name',
      'applicant name',
      'printed name',
      'print name',
      'legal name',
      'complete name',
    ]) ||
        normalized == 'name') {
      return make('full_name', 'Full name', profile.effectiveFullName);
    }

    // Address parts (specific before generic).
    if (_matchesAny(normalized, const [
      'postal code',
      'postcode',
      'zip code',
      'zip',
      'zipcode',
      'pin code',
    ])) {
      return make('postal_code', 'Postal / ZIP code', profile.postalCode);
    }

    if (_matchesAny(normalized, const [
      'city',
      'town',
      'city town',
      'municipality',
    ])) {
      return make('city', 'City', profile.city);
    }

    if (_matchesAny(normalized, const [
      'state',
      'province',
      'region',
      'county',
      'state province',
      'state region',
    ])) {
      return make('state_region', 'State / Region', profile.stateRegion);
    }

    if (_matchesAny(normalized, const [
      'country',
      'country region',
    ])) {
      return make('country', 'Country', profile.country);
    }

    if (_matchesAny(normalized, const [
      'street address',
      'street',
      'address line 1',
      'address 1',
      'house address',
    ])) {
      return make('street_address', 'Street address', profile.streetAddress);
    }

    if (_matchesAny(normalized, const [
      'residential address',
      'home address',
      'mailing address',
      'full address',
      'permanent address',
      'current address',
      'postal address',
      'physical address',
    ]) ||
        normalized == 'address') {
      return make(
        'full_address',
        'Full address',
        profile.formattedAddress ?? profile.streetAddress,
      );
    }

    return null;
  }

  static bool _isBlocked(String normalized) {
    for (final blocked in _blockedContextTokens) {
      if (_containsWholePhrase(normalized, blocked)) {
        return true;
      }
    }
    return false;
  }

  static bool _matchesAny(String normalized, List<String> phrases) {
    for (final phrase in phrases) {
      if (normalized == phrase || _containsWholePhrase(normalized, phrase)) {
        return true;
      }
    }
    return false;
  }

  static bool _containsWholePhrase(String text, String phrase) {
    if (phrase.isEmpty) {
      return false;
    }
    final pattern = RegExp('(^|\\s)${RegExp.escape(phrase)}(\\s|\$)');
    return pattern.hasMatch(text);
  }

  static String _normalize(String input) {
    return input
        .toLowerCase()
        .replaceAll(RegExp(r'[_./\\\-:()[\],*#]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
