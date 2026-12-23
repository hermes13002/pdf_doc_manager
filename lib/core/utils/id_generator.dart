import 'package:uuid/uuid.dart';

/// Generates RFC 4122 v4 UUID strings for database entities.
abstract final class IdGenerator {
  static const Uuid _uuid = Uuid();

  static String next() => _uuid.v4();
}

