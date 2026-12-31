import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/repositories/user_profile_repository.dart';

/// Drift-backed implementation of [UserProfileRepository].
class DriftUserProfileRepository implements UserProfileRepository {
  DriftUserProfileRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<UserProfile> watchProfile() {
    final query = _db.select(_db.userProfileTable)
      ..where((t) => t.id.equals(UserProfile.singletonId));
    return query.watchSingleOrNull().map(_mapRow);
  }

  @override
  Future<UserProfile> getProfile() async {
    final row = await (_db.select(_db.userProfileTable)
          ..where((t) => t.id.equals(UserProfile.singletonId)))
        .getSingleOrNull();
    return _mapRow(row);
  }

  @override
  Future<void> saveProfile(UserProfile profile) async {
    final now = DateTime.now();
    await _db.into(_db.userProfileTable).insertOnConflictUpdate(
          UserProfileTableCompanion(
            id: const Value(UserProfile.singletonId),
            firstName: Value(_normalizeNullable(profile.firstName)),
            middleName: Value(_normalizeNullable(profile.middleName)),
            lastName: Value(_normalizeNullable(profile.lastName)),
            fullName: Value(_normalizeNullable(profile.fullName)),
            email: Value(_normalizeNullable(profile.email)),
            phone: Value(_normalizeNullable(profile.phone)),
            streetAddress: Value(_normalizeNullable(profile.streetAddress)),
            city: Value(_normalizeNullable(profile.city)),
            stateRegion: Value(_normalizeNullable(profile.stateRegion)),
            postalCode: Value(_normalizeNullable(profile.postalCode)),
            country: Value(_normalizeNullable(profile.country)),
            dateOfBirth: Value(_normalizeNullable(profile.dateOfBirth)),
            gender: Value(_normalizeNullable(profile.gender)),
            customFieldsJson: Value(
              profile.customFields.isEmpty
                  ? null
                  : CustomProfileField.encodeList(profile.customFields),
            ),
            autofillEnabled: Value(profile.autofillEnabled),
            onboardingCompleted: Value(profile.onboardingCompleted),
            reminderDismissedAt: Value(profile.reminderDismissedAt),
            updatedAt: Value(now),
          ),
        );
  }

  @override
  Future<void> completeOnboarding(UserProfile profile) async {
    final now = DateTime.now();
    await saveProfile(
      profile.copyWith(
        onboardingCompleted: true,
        reminderDismissedAt: now,
      ),
    );
  }

  @override
  Future<void> dismissProfileReminder() async {
    final existing = await getProfile();
    await saveProfile(
      existing.copyWith(
        onboardingCompleted: true,
        reminderDismissedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<void> setAutofillEnabled(bool enabled) async {
    final existing = await getProfile();
    await saveProfile(existing.copyWith(autofillEnabled: enabled));
  }

  @override
  Future<void> clearProfile() async {
    final existing = await getProfile();
    await saveProfile(
      UserProfile(
        autofillEnabled: existing.autofillEnabled,
        onboardingCompleted: existing.onboardingCompleted,
        reminderDismissedAt: DateTime.now(),
      ),
    );
  }

  UserProfile _mapRow(UserProfileRow? row) {
    if (row == null) {
      return const UserProfile();
    }
    return UserProfile(
      firstName: row.firstName,
      middleName: row.middleName,
      lastName: row.lastName,
      fullName: row.fullName,
      email: row.email,
      phone: row.phone,
      streetAddress: row.streetAddress,
      city: row.city,
      stateRegion: row.stateRegion,
      postalCode: row.postalCode,
      country: row.country,
      dateOfBirth: row.dateOfBirth,
      gender: row.gender,
      customFields: CustomProfileField.decodeList(row.customFieldsJson),
      autofillEnabled: row.autofillEnabled,
      onboardingCompleted: row.onboardingCompleted,
      reminderDismissedAt: row.reminderDismissedAt,
      updatedAt: row.updatedAt,
    );
  }

  String? _normalizeNullable(String? raw) {
    final trimmed = raw?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}
