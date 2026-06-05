import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../errors/app_error.dart';

class DioClient {
  static Dio? _instance;

  static Dio get instance {
    _instance ??= _createDio();
    return _instance!;
  }

  static Dio _createDio() {
    final dio = Dio(BaseOptions(
      connectTimeout: const Duration(milliseconds: ApiConstants.connectTimeout),
      receiveTimeout: const Duration(milliseconds: ApiConstants.receiveTimeout),
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onError: (DioException e, handler) {
        if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.connectionError) {
          handler.reject(DioException(
            requestOptions: e.requestOptions,
            error: const NetworkError(),
          ));
        } else if (e.response != null) {
          handler.reject(DioException(
            requestOptions: e.requestOptions,
            error: ApiError(
              'Server error ${e.response?.statusCode}',
              statusCode: e.response?.statusCode,
            ),
          ));
        } else {
          handler.next(e);
        }
      },
    ));

    return dio;
  }
}
