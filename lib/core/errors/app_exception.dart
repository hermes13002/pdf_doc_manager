/// Base exception type for GED application errors.
class AppException implements Exception {
  const AppException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() =>
      cause == null ? 'AppException: $message' : 'AppException: $message ($cause)';
}

/// Thrown when local file storage initialization or operations fail.
class StorageException extends AppException {
  const StorageException(super.message, {super.cause});
}

/// Thrown when local database operations fail.
class DatabaseException extends AppException {
  const DatabaseException(super.message, {super.cause});
}

