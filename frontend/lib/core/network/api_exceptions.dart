import 'package:dio/dio.dart';

class ApiExceptions {
  static String getMessage(DioException error) {
    final responseData = error.response?.data;

    if (responseData is Map<String, dynamic>) {
      return responseData['message']?.toString() ?? 'Something went wrong.';
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timed out. Please try again.';

      case DioExceptionType.connectionError:
        return 'Unable to connect to server.';

      case DioExceptionType.cancel:
        return 'Request cancelled.';

      default:
        return 'Unexpected error occurred.';
    }
  }
}
