sealed class Result<T> {
  const Result();

  R fold<R>(
    R Function(Exception error) onFailure,
    R Function(T value) onSuccess,
  );
}

final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;

  @override
  R fold<R>(
    R Function(Exception error) onFailure,
    R Function(T value) onSuccess,
  ) => onSuccess(value);
}

final class Failure<T> extends Result<T> {
  const Failure(this.error);

  final Exception error;

  @override
  R fold<R>(
    R Function(Exception error) onFailure,
    R Function(T value) onSuccess,
  ) => onFailure(error);
}

extension ResultUnwrap<T> on Result<T> {
  T getOrThrow() => fold((error) => throw error, (value) => value);
}
