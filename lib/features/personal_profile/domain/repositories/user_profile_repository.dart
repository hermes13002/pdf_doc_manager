import '../models/user_profile.dart';

/// Contract for persisting the device-local personal information profile.
abstract class UserProfileRepository {
  Stream<UserProfile> watchProfile();

  Future<UserProfile> getProfile();

  Future<void> saveProfile(UserProfile profile);

  /// Saves the initial first-entry details, marks onboarding complete, and
  /// snoozes the Home reminder so users land on a clean Home screen first.
  Future<void> completeOnboarding(UserProfile profile);

  /// Snoozes the Home profile reminder card for the next cooldown period.
  Future<void> dismissProfileReminder();

  Future<void> setAutofillEnabled(bool enabled);

  /// Clears saved personal details while keeping onboarding marked complete.
  Future<void> clearProfile();
}
