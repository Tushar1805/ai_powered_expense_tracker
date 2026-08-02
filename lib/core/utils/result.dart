/// A minimal, dependency-free Either/Result type.
/// Chosen over adding `dartz` as a dependency purely for this — the app
/// only needs two cases and a couple of helpers, so a hand-rolled sealed
/// class keeps the dependency surface smaller and the code easier to read
/// for reviewers who haven't seen fpdart/dartz before.
sealed class Result<T> {
  const Result();

  const factory Result.success(T data) = Success<T>;
  const factory Result.failure(AppFailure failure) = Failure<T>;

  R when<R>({
    required R Function(T data) success,
    required R Function(AppFailure failure) failure,
  }) {
    final self = this;
    if (self is Success<T>) return success(self.data);
    if (self is Failure<T>) return failure(self.failure);
    throw StateError('Unreachable');
  }

  bool get isSuccess => this is Success<T>;
}

final class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

final class Failure<T> extends Result<T> {
  final AppFailure failure;
  const Failure(this.failure);
}

/// User-facing failure reasons. Kept intentionally small and specific so
/// the UI layer can show meaningful messages instead of generic errors.
class AppFailure {
  final String message;
  final AppFailureType type;

  const AppFailure(this.message, {this.type = AppFailureType.unknown});

  factory AppFailure.database(String message) =>
      AppFailure(message, type: AppFailureType.database);

  factory AppFailure.network(String message) =>
      AppFailure(message, type: AppFailureType.network);

  factory AppFailure.aiParsing(String message) =>
      AppFailure(message, type: AppFailureType.aiParsing);

  factory AppFailure.validation(String message) =>
      AppFailure(message, type: AppFailureType.validation);

  factory AppFailure.notConfigured(String message) =>
      AppFailure(message, type: AppFailureType.notConfigured);

  @override
  String toString() => message;
}

enum AppFailureType { database, network, aiParsing, validation, notConfigured, unknown }
