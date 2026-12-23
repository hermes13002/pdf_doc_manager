/// Validation result for recipient form fields.
class RecipientValidationErrors {
  const RecipientValidationErrors({
    this.nameError,
    this.emailError,
    this.phoneError,
    this.contactMissingError,
  });

  final String? nameError;
  final String? emailError;
  final String? phoneError;
  final String? contactMissingError;

  bool get isValid =>
      nameError == null &&
      emailError == null &&
      phoneError == null &&
      contactMissingError == null;
}

/// Validates recipient full name, email, and phone without forcing both
/// email and phone when at least one is supplied.
abstract final class RecipientValidator {
  static final RegExp _emailRegex = RegExp(
    r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$',
  );

  static final RegExp _phoneAllowedChars = RegExp(r'^[+\d\s\-()]+$');

  static String? validateName(String? raw) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) {
      return 'Please enter a full name.';
    }
    if (value.length > 160) {
      return 'Name must be 160 characters or fewer.';
    }
    return null;
  }

  static String? validateOptionalEmail(String? raw) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) {
      return null;
    }
    if (!_emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  static String? validateOptionalPhone(String? raw) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) {
      return null;
    }
    if (!_phoneAllowedChars.hasMatch(value)) {
      return 'Use only numbers, spaces, +, -, or parentheses.';
    }
    final digitsOnly = value.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length < 6 || digitsOnly.length > 16) {
      return 'Please enter a valid phone number (6–16 digits).';
    }
    return null;
  }

  static RecipientValidationErrors validateAll({
    required String name,
    String? email,
    String? phone,
  }) {
    final trimmedEmail = (email ?? '').trim();
    final trimmedPhone = (phone ?? '').trim();
    final missingBoth = trimmedEmail.isEmpty && trimmedPhone.isEmpty;

    return RecipientValidationErrors(
      nameError: validateName(name),
      emailError: validateOptionalEmail(trimmedEmail),
      phoneError: validateOptionalPhone(trimmedPhone),
      contactMissingError: missingBoth
          ? 'Please enter at least an email address or a phone number.'
          : null,
    );
  }
}

