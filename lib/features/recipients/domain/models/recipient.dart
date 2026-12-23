/// Supported preferred sharing channels for saved recipients.
enum RecipientChannel {
  email('email', 'Email'),
  whatsapp('whatsapp', 'WhatsApp'),
  other('other', 'Other app');

  const RecipientChannel(this.storageKey, this.label);

  final String storageKey;
  final String label;

  static RecipientChannel fromKey(String key) {
    return RecipientChannel.values.firstWhere(
      (channel) => channel.storageKey == key,
      orElse: () => RecipientChannel.email,
    );
  }
}

/// Optional preferred email client note for email recipients.
enum PreferredEmailApp {
  any('any', 'Any email app'),
  gmail('gmail', 'Gmail'),
  outlook('outlook', 'Outlook');

  const PreferredEmailApp(this.storageKey, this.label);

  final String storageKey;
  final String label;

  static PreferredEmailApp fromKey(String? key) {
    if (key == null || key.isEmpty) {
      return PreferredEmailApp.any;
    }
    return PreferredEmailApp.values.firstWhere(
      (app) => app.storageKey == key,
      orElse: () => PreferredEmailApp.any,
    );
  }
}

/// Sorting modes supported on the Contacts screen.
enum RecipientSortOrder {
  name('Name'),
  recentlyUsed('Recently used');

  const RecipientSortOrder(this.label);

  final String label;
}

/// Domain model for a frequently used sharing recipient.
class Recipient {
  const Recipient({
    required this.id,
    required this.displayName,
    required this.channel,
    String? contactValue,
    this.email,
    this.phone,
    this.preferredEmailApp = PreferredEmailApp.any,
    this.notes,
    this.isFavorite = false,
    this.shareCount = 0,
    required this.createdAt,
    required this.updatedAt,
    this.lastSharedAt,
  }) : contactValue = contactValue ??
            (channel == RecipientChannel.email
                ? (email ?? phone ?? '')
                : (phone ?? email ?? ''));

  final String id;
  final String displayName;
  final RecipientChannel channel;

  /// Primary contact summary string preserved for backward compatibility.
  final String contactValue;

  final String? email;
  final String? phone;
  final PreferredEmailApp preferredEmailApp;
  final String? notes;
  final bool isFavorite;
  final int shareCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastSharedAt;

  bool get hasEmail => email != null && email!.trim().isNotEmpty;
  bool get hasPhone => phone != null && phone!.trim().isNotEmpty;

  /// Returns the most relevant contact detail to display or copy for [channel].
  String get primaryDetail {
    if (channel == RecipientChannel.email && hasEmail) {
      return email!.trim();
    }
    if (channel == RecipientChannel.whatsapp && hasPhone) {
      return phone!.trim();
    }
    if (hasEmail) {
      return email!.trim();
    }
    if (hasPhone) {
      return phone!.trim();
    }
    return contactValue;
  }

  /// Secondary detail when both email and phone are stored.
  String? get secondaryDetail {
    if (hasEmail && hasPhone) {
      return primaryDetail == email!.trim() ? phone!.trim() : email!.trim();
    }
    return null;
  }

  Recipient copyWith({
    String? id,
    String? displayName,
    RecipientChannel? channel,
    String? contactValue,
    String? email,
    bool clearEmail = false,
    String? phone,
    bool clearPhone = false,
    PreferredEmailApp? preferredEmailApp,
    String? notes,
    bool clearNotes = false,
    bool? isFavorite,
    int? shareCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastSharedAt,
  }) {
    final nextEmail = clearEmail ? null : (email ?? this.email);
    final nextPhone = clearPhone ? null : (phone ?? this.phone);
    final nextChannel = channel ?? this.channel;
    return Recipient(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      channel: nextChannel,
      contactValue: contactValue,
      email: nextEmail,
      phone: nextPhone,
      preferredEmailApp: preferredEmailApp ?? this.preferredEmailApp,
      notes: clearNotes ? null : (notes ?? this.notes),
      isFavorite: isFavorite ?? this.isFavorite,
      shareCount: shareCount ?? this.shareCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastSharedAt: lastSharedAt ?? this.lastSharedAt,
    );
  }
}
