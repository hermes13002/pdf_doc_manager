/// Channel used when a document was shared.
enum ShareChannel {
  email('email', 'Email'),
  whatsapp('whatsapp', 'WhatsApp'),
  other('other', 'Other app');

  const ShareChannel(this.storageKey, this.label);

  final String storageKey;
  final String label;

  static ShareChannel fromKey(String key) {
    return ShareChannel.values.firstWhere(
      (channel) => channel.storageKey == key,
      orElse: () => ShareChannel.other,
    );
  }
}

/// Which version of a document was shared.
enum SharedDocumentVersion {
  original('original', 'Original'),
  edited('edited', 'Edited');

  const SharedDocumentVersion(this.storageKey, this.label);

  final String storageKey;
  final String label;

  static SharedDocumentVersion fromKey(String key) {
    return SharedDocumentVersion.values.firstWhere(
      (version) => version.storageKey == key,
      orElse: () => SharedDocumentVersion.original,
    );
  }
}

/// Accurate local lifecycle status of a sharing action.
///
/// GED never claims external delivery merely because Android's share sheet opened.
enum ShareStatus {
  prepared('prepared', 'Prepared'),
  userConfirmed('user_confirmed', 'User confirmed'),
  cancelled('cancelled', 'Cancelled');

  const ShareStatus(this.storageKey, this.label);

  final String storageKey;
  final String label;

  static ShareStatus fromKey(String key) {
    return ShareStatus.values.firstWhere(
      (status) => status.storageKey == key,
      orElse: () => ShareStatus.prepared,
    );
  }
}

/// Domain model representing a historical document share event.
class ShareRecord {
  const ShareRecord({
    required this.id,
    required this.documentId,
    this.recipientId,
    required this.channel,
    required this.recipientSnapshot,
    this.documentTitleSnapshot = '',
    this.documentVersion = SharedDocumentVersion.original,
    this.status = ShareStatus.prepared,
    required this.sharedFilePath,
    required this.sharedAt,
    this.confirmedAt,
  });

  final String id;
  final String documentId;
  final String? recipientId;
  final ShareChannel channel;
  final String recipientSnapshot;
  final String documentTitleSnapshot;
  final SharedDocumentVersion documentVersion;
  final ShareStatus status;
  final String sharedFilePath;
  final DateTime sharedAt;
  final DateTime? confirmedAt;

  ShareRecord copyWith({
    ShareStatus? status,
    DateTime? confirmedAt,
  }) {
    return ShareRecord(
      id: id,
      documentId: documentId,
      recipientId: recipientId,
      channel: channel,
      recipientSnapshot: recipientSnapshot,
      documentTitleSnapshot: documentTitleSnapshot,
      documentVersion: documentVersion,
      status: status ?? this.status,
      sharedFilePath: sharedFilePath,
      sharedAt: sharedAt,
      confirmedAt: confirmedAt ?? this.confirmedAt,
    );
  }
}
