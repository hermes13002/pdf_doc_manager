import 'dart:convert';

import 'package:flutter/foundation.dart';

/// User-defined personal info entry (for example: "Nationality", "Company").
@immutable
class CustomProfileField {
  const CustomProfileField({
    required this.id,
    required this.label,
    required this.value,
  });

  final String id;
  final String label;
  final String value;

  CustomProfileField copyWith({
    String? id,
    String? label,
    String? value,
  }) {
    return CustomProfileField(
      id: id ?? this.id,
      label: label ?? this.label,
      value: value ?? this.value,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'label': label,
        'value': value,
      };

  factory CustomProfileField.fromJson(Map<String, Object?> json) {
    return CustomProfileField(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? '',
      value: json['value'] as String? ?? '',
    );
  }

  static String encodeList(List<CustomProfileField> fields) {
    return jsonEncode([for (final f in fields) f.toJson()]);
  }

  static List<CustomProfileField> decodeList(String? rawJson) {
    if (rawJson == null || rawJson.trim().isEmpty) {
      return const [];
    }
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! List) {
        return const [];
      }
      return [
        for (final item in decoded)
          if (item is Map<String, Object?>)
            CustomProfileField.fromJson(item)
          else if (item is Map)
            CustomProfileField.fromJson(
              item.map((k, v) => MapEntry(k.toString(), v)),
            ),
      ].where((f) => f.label.trim().isNotEmpty).toList();
    } catch (_) {
      return const [];
    }
  }
}

/// Entry presented in quick-insert pickers inside the manual PDF editor.
@immutable
class ProfileQuickInsertItem {
  const ProfileQuickInsertItem({
    required this.key,
    required this.label,
    required this.value,
    this.isCustom = false,
    this.isDate = false,
  });

  final String key;
  final String label;
  final String value;
  final bool isCustom;
  final bool isDate;
}

/// Local, offline-first personal information profile used for autofill and
/// one-tap quick insertion.
@immutable
class UserProfile {
  const UserProfile({
    this.firstName,
    this.middleName,
    this.lastName,
    this.fullName,
    this.email,
    this.phone,
    this.streetAddress,
    this.city,
    this.stateRegion,
    this.postalCode,
    this.country,
    this.dateOfBirth,
    this.gender,
    this.customFields = const [],
    this.autofillEnabled = true,
    this.onboardingCompleted = false,
    this.reminderDismissedAt,
    this.updatedAt,
  });

  static const String singletonId = 'default';
  static const int coreFieldTotal = 6;
  static const Duration defaultReminderCooldown = Duration(days: 7);
  static const List<String> genderOptions = ['Male', 'Female', 'Other'];

  final String? firstName;
  final String? middleName;
  final String? lastName;
  final String? fullName;
  final String? email;
  final String? phone;
  final String? streetAddress;
  final String? city;
  final String? stateRegion;
  final String? postalCode;
  final String? country;
  final String? dateOfBirth;
  final String? gender;
  final List<CustomProfileField> customFields;
  final bool autofillEnabled;
  final bool onboardingCompleted;
  final DateTime? reminderDismissedAt;
  final DateTime? updatedAt;

  /// Normalized full name falling back to joined first/middle/last parts.
  String? get effectiveFullName {
    final explicit = _nonEmpty(fullName);
    if (explicit != null) {
      return explicit;
    }
    final parts = [
      _nonEmpty(firstName),
      _nonEmpty(middleName),
      _nonEmpty(lastName),
    ].whereType<String>().toList();
    if (parts.isEmpty) {
      return null;
    }
    return parts.join(' ');
  }

  /// Single-line formatted postal address assembled from saved parts.
  String? get formattedAddress {
    final parts = [
      _nonEmpty(streetAddress),
      _nonEmpty(city),
      _nonEmpty(stateRegion),
      _nonEmpty(postalCode),
      _nonEmpty(country),
    ].whereType<String>().toList();
    if (parts.isEmpty) {
      return null;
    }
    return parts.join(', ');
  }

  /// Returns all non-empty profile entries ready for one-tap insertion.
  List<ProfileQuickInsertItem> toQuickInsertItems() {
    final items = <ProfileQuickInsertItem>[];

    void add(String key, String label, String? raw, {bool isDate = false}) {
      final value = _nonEmpty(raw);
      if (value != null) {
        items.add(
          ProfileQuickInsertItem(
            key: key,
            label: label,
            value: value,
            isDate: isDate,
          ),
        );
      }
    }

    add('full_name', 'Full name', effectiveFullName);
    add('first_name', 'First name', firstName);
    add('middle_name', 'Middle name', middleName);
    add('last_name', 'Last name', lastName);
    add('email', 'Email address', email);
    add('phone', 'Phone number', phone);
    add('street_address', 'Street address', streetAddress);
    add('full_address', 'Full address', formattedAddress);
    add('city', 'City', city);
    add('state_region', 'State / Region', stateRegion);
    add('postal_code', 'Postal / ZIP code', postalCode);
    add('country', 'Country', country);
    add('date_of_birth', 'Date of birth', dateOfBirth, isDate: true);
    add('gender', 'Gender', gender);

    for (final custom in customFields) {
      final label = _nonEmpty(custom.label);
      final value = _nonEmpty(custom.value);
      if (label != null && value != null) {
        items.add(
          ProfileQuickInsertItem(
            key: 'custom:${custom.id}',
            label: label,
            value: value,
            isCustom: true,
          ),
        );
      }
    }

    return items;
  }

  bool get isEmpty => toQuickInsertItems().isEmpty;

  int get savedFieldCount => toQuickInsertItems().length;

  /// Labels of the 6 core onboarding fields that are still blank.
  List<String> get missingCoreFieldLabels {
    final missing = <String>[];
    if (_nonEmpty(firstName) == null) missing.add('First name');
    if (_nonEmpty(lastName) == null) missing.add('Last name');
    if (_nonEmpty(email) == null) missing.add('Email');
    if (_nonEmpty(phone) == null) missing.add('Phone');
    if (_nonEmpty(dateOfBirth) == null) missing.add('Date of birth');
    if (_nonEmpty(gender) == null) missing.add('Gender');
    return missing;
  }

  int get coreCompletedCount => coreFieldTotal - missingCoreFieldLabels.length;

  bool get hasAllCoreFields => missingCoreFieldLabels.isEmpty;

  /// Returns `true` when the periodic dismissible Home reminder should appear:
  /// onboarding is done, at least one of the 6 core fields is missing, and
  /// either it was never dismissed/snoozed or [cooldown] has elapsed.
  bool shouldShowProfileReminder({
    DateTime? now,
    Duration cooldown = defaultReminderCooldown,
  }) {
    if (!onboardingCompleted || hasAllCoreFields) {
      return false;
    }
    final dismissedAt = reminderDismissedAt;
    if (dismissedAt == null) {
      return true;
    }
    final reference = now ?? DateTime.now();
    return reference.difference(dismissedAt) >= cooldown;
  }

  UserProfile copyWith({
    String? firstName,
    String? middleName,
    String? lastName,
    String? fullName,
    String? email,
    String? phone,
    String? streetAddress,
    String? city,
    String? stateRegion,
    String? postalCode,
    String? country,
    String? dateOfBirth,
    String? gender,
    bool clearGender = false,
    List<CustomProfileField>? customFields,
    bool? autofillEnabled,
    bool? onboardingCompleted,
    DateTime? reminderDismissedAt,
    bool clearReminderDismissedAt = false,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      firstName: firstName ?? this.firstName,
      middleName: middleName ?? this.middleName,
      lastName: lastName ?? this.lastName,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      streetAddress: streetAddress ?? this.streetAddress,
      city: city ?? this.city,
      stateRegion: stateRegion ?? this.stateRegion,
      postalCode: postalCode ?? this.postalCode,
      country: country ?? this.country,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: clearGender ? null : (gender ?? this.gender),
      customFields: customFields ?? this.customFields,
      autofillEnabled: autofillEnabled ?? this.autofillEnabled,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      reminderDismissedAt: clearReminderDismissedAt
          ? null
          : (reminderDismissedAt ?? this.reminderDismissedAt),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static String? _nonEmpty(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}
