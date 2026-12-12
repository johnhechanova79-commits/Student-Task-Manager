class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

String readableError(Object error) => error is AppException
    ? error.message
    : 'Could not save your data on this device. Please try again.';
