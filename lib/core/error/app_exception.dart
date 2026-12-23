/// A failure the UI can show without knowing how the request was made.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The device could not reach DummyJSON.
class NetworkException extends AppException {
  const NetworkException()
    : super(
        'No internet connection. Check your connection and try again.',
      );
}

/// DummyJSON responded, but the response was not usable.
class ServerException extends AppException {
  const ServerException(super.message);
}
