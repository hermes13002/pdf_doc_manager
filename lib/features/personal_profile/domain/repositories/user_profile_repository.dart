import '../models/user_profile.dart';

/// Contract for persisting the device-local personal information profile.
abstract class UserProfileRepository {
  Stream<UserProfile> watchProfile();

  Future<UserProfile> getProfile();

  Future<void> saveProfile(UserProfile profile);

  Future<void> setAutofillEnabled(bool enabled);

  Future<void> clearProfile();
}
