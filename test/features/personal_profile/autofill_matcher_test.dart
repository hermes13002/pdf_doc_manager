import 'package:flutter_test/flutter_test.dart';
import 'package:ged/features/personal_profile/domain/models/user_profile.dart';
import 'package:ged/features/personal_profile/domain/services/autofill_matcher.dart';

void main() {
  const profile = UserProfile(
    firstName: 'Ada',
    middleName: 'Lovelace',
    lastName: 'Byron',
    email: 'ada@veloleaf.app',
    phone: '+447700900123',
    streetAddress: '12 Oak Street',
    city: 'London',
    stateRegion: 'Greater London',
    postalCode: 'SW1A 1AA',
    country: 'United Kingdom',
    dateOfBirth: 'Dec 10, 1815',
    customFields: [
      CustomProfileField(id: 'c1', label: 'Company', value: 'Analytical Labs'),
      CustomProfileField(id: 'c2', label: 'Job Title', value: 'Lead Engineer'),
    ],
  );

  test('matches core fields and common synonyms', () {
    expect(
      AutofillMatcher.match(profile: profile, label: 'First Name')?.value,
      'Ada',
    );
    expect(
      AutofillMatcher.match(profile: profile, label: 'Surname')?.value,
      'Byron',
    );
    expect(
      AutofillMatcher.match(profile: profile, label: 'Full Name')?.value,
      'Ada Lovelace Byron',
    );
    expect(
      AutofillMatcher.match(profile: profile, label: 'E-mail Address')?.value,
      'ada@veloleaf.app',
    );
    expect(
      AutofillMatcher.match(profile: profile, label: 'Mobile No.')?.value,
      '+447700900123',
    );
    expect(
      AutofillMatcher.match(profile: profile, label: 'Tel:')?.value,
      '+447700900123',
    );
    expect(
      AutofillMatcher.match(profile: profile, label: 'ZIP Code')?.value,
      'SW1A 1AA',
    );
    expect(
      AutofillMatcher.match(profile: profile, label: 'Town / City')?.value,
      'London',
    );
    expect(
      AutofillMatcher.match(profile: profile, label: 'Residential Address')
          ?.value,
      '12 Oak Street, London, Greater London, SW1A 1AA, United Kingdom',
    );
    expect(
      AutofillMatcher.match(
        profile: profile,
        label: 'DOB',
        isDateField: true,
      )?.value,
      'Dec 10, 1815',
    );
  });

  test('matches user-defined custom fields', () {
    final company = AutofillMatcher.match(profile: profile, label: 'Company');
    expect(company, isNotNull);
    expect(company!.isCustom, isTrue);
    expect(company.value, 'Analytical Labs');

    final role = AutofillMatcher.match(
      profile: profile,
      label: 'Current Job Title',
    );
    expect(role?.value, 'Lead Engineer');
  });

  test('never guesses on ambiguous, third-party, or sensitive fields', () {
    const shouldNotMatch = [
      'Name of Referee',
      'Employer Phone Number',
      'Emergency Contact Email',
      'Next of Kin Name',
      'Spouse Full Name',
      'Guardian Address',
      'Witness Name',
      'Company Address',
      'Password',
      'Bank Account Number',
      'SSN',
      'Passport Number',
    ];

    for (final label in shouldNotMatch) {
      expect(
        AutofillMatcher.match(profile: profile, label: label),
        isNull,
        reason: 'Expected "$label" NOT to autofill user profile data',
      );
    }
  });

  test('respects autofillEnabled toggle and date field restrictions', () {
    final disabled = profile.copyWith(autofillEnabled: false);
    expect(
      AutofillMatcher.match(profile: disabled, label: 'Email Address'),
      isNull,
    );

    expect(
      AutofillMatcher.match(
        profile: profile,
        label: 'Date Signed',
        isDateField: true,
      ),
      isNull,
    );
  });

  test('matches gender/sex and tracks core completion + 7-day reminder cooldown',
      () {
    final withGender = profile.copyWith(gender: 'Female');
    expect(
      AutofillMatcher.match(profile: withGender, label: 'Gender')?.value,
      'Female',
    );
    expect(
      AutofillMatcher.match(profile: withGender, label: 'Sex')?.value,
      'Female',
    );
    expect(
      AutofillMatcher.match(profile: withGender, label: 'Spouse Gender'),
      isNull,
    );

    // All 6 core fields present -> never show reminder.
    final complete = withGender.copyWith(onboardingCompleted: true);
    expect(complete.hasAllCoreFields, isTrue);
    expect(complete.coreCompletedCount, UserProfile.coreFieldTotal);
    expect(complete.shouldShowProfileReminder(), isFalse);

    // Incomplete profile before onboarding -> never show Home reminder.
    const preOnboarding = UserProfile(firstName: 'Ada');
    expect(preOnboarding.shouldShowProfileReminder(), isFalse);

    // Incomplete profile just skipped/snoozed -> hidden until 7 days pass.
    final t0 = DateTime(2026, 12, 1);
    final snoozed = UserProfile(
      firstName: 'Ada',
      onboardingCompleted: true,
      reminderDismissedAt: t0,
    );
    expect(snoozed.coreCompletedCount, 1);
    expect(
      snoozed.missingCoreFieldLabels,
      ['Last name', 'Email', 'Phone', 'Date of birth', 'Gender'],
    );
    expect(
      snoozed.shouldShowProfileReminder(now: t0.add(const Duration(days: 6))),
      isFalse,
    );
    expect(
      snoozed.shouldShowProfileReminder(now: t0.add(const Duration(days: 7))),
      isTrue,
    );
  });
}
