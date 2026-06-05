abstract class AppError implements Exception {
  final String message;
  const AppError(this.message);

  @override
  String toString() => message;
}

class NetworkError extends AppError {
  const NetworkError([super.message = 'Network error. Check your connection.']);
}

class ApiError extends AppError {
  final int? statusCode;
  const ApiError(super.message, {this.statusCode});
}

class NotFoundError extends AppError {
  const NotFoundError([super.message = 'Content not found.']);
}

class CacheError extends AppError {
  const CacheError([super.message = 'Local storage error.']);
}
