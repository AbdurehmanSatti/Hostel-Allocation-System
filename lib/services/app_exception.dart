/// Thrown by the services with a message that can be shown to the user as-is.
class AppException implements Exception {
  final String message;
  AppException(this.message);

  @override
  String toString() => message;
}
