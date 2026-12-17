sealed class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

class ClientException extends AppException {
  final int statusCode;
  final Map<String, dynamic>? errors;
  const ClientException(super.message, this.statusCode, {this.errors});
}

class ServerException extends AppException {
  const ServerException(super.message);
}

class NetworkException extends AppException {
  const NetworkException(super.message);
}

class UnknownException extends AppException {
  const UnknownException(super.message);
}
