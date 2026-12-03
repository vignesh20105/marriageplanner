/// Base typed failure surfaced across repositories and controllers.
sealed class AppFailure implements Exception {
  const AppFailure(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}

/// Validation failure triggered by invalid user input or domain rules.
final class ValidationFailure extends AppFailure {
  const ValidationFailure(super.message, [super.cause]);
}

/// Persistence failure triggered by SQLite / Drift operations.
final class DatabaseFailure extends AppFailure {
  const DatabaseFailure(super.message, [super.cause]);
}

/// Backup export, parsing, validation, or restore failure.
final class BackupFailure extends AppFailure {
  const BackupFailure(super.message, [super.cause]);
}

/// Maps low-level exceptions to safe, user-readable [AppFailure] instances.
AppFailure mapToAppFailure(Object error, {required String fallbackMessage}) {
  if (error is AppFailure) {
    return error;
  }
  final text = error.toString().toLowerCase();
  if (text.contains('unique constraint')) {
    return ValidationFailure('A record with this value already exists.', error);
  }
  if (text.contains('foreign key constraint')) {
    return ValidationFailure(
      'This item cannot be deleted because other records depend on it.',
      error,
    );
  }
  return DatabaseFailure(fallbackMessage, error);
}
