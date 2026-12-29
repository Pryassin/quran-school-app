import 'package:dio/dio.dart';

extension ApiError on DioException {
  /// Whether the backend could not be reached.
  bool get isConnectionProblem => switch (type) {
    DioExceptionType.connectionError ||
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => true,
    _ => false,
  };

  /// The backend's name for the problem, such as "File.TooLarge".
  String? get code => switch (response?.data) {
    {'type': final String code} => code,
    _ => null,
  };
}
