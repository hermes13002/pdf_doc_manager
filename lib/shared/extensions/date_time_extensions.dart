import 'package:intl/intl.dart';

/// Human-friendly date formatting helpers for everyday users.
extension DateTimeFormattingX on DateTime {
  String toFriendlyDate() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(year, month, day);
    final diffDays = today.difference(date).inDays;

    if (diffDays == 0) {
      return 'Today, ${DateFormat.jm().format(this)}';
    }
    if (diffDays == 1) {
      return 'Yesterday';
    }
    if (diffDays > 1 && diffDays < 7) {
      return DateFormat('EEEE').format(this);
    }
    return DateFormat('MMM d, y').format(this);
  }
}

/// Human-friendly byte size formatting.
extension FileSizeFormattingX on int {
  String toReadableFileSize() {
    if (this < 1024) {
      return '$this B';
    }
    final kb = this / 1024;
    if (kb < 1024) {
      return '${kb.toStringAsFixed(kb < 10 ? 1 : 0)} KB';
    }
    final mb = kb / 1024;
    return '${mb.toStringAsFixed(mb < 10 ? 1 : 0)} MB';
  }
}

