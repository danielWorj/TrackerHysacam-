
class RepositoryResult<T> {
  final T? data;
  final String? error;
  final bool success;

  const RepositoryResult._({
    this.data,
    this.error,
    required this.success,
  });

  /// Construit un résultat de succès avec la donnée [data].
  factory RepositoryResult.ok(T data) =>
      RepositoryResult._(data: data, success: true);

  /// Construit un résultat d'échec avec le message [message].
  factory RepositoryResult.fail(String message) =>
      RepositoryResult._(error: message, success: false);
}