import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';

/// Dio HTTP client with interceptors for error handling and logging
class DioClient {
  late final Dio _dio;

  DioClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: AppConstants.connectionTimeout,
        receiveTimeout: AppConstants.receiveTimeout,
        contentType: 'application/json',
        headers: {'Accept': 'application/json'},
      ),
    );

    // Add interceptors
    _dio.interceptors.addAll([
      LoggingInterceptor(),
      ErrorHandlingInterceptor(),
    ]);
  }

  Dio get dio => _dio;

  Future<dynamic> get(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParameters,
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<dynamic> post(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.post(
        endpoint,
        data: data,
        queryParameters: queryParameters,
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<dynamic> put(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.put(
        endpoint,
        data: data,
        queryParameters: queryParameters,
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<dynamic> delete(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.delete(
        endpoint,
        queryParameters: queryParameters,
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }
}

/// Logging Interceptor - Logs all HTTP requests and responses
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    debugLog('>>> REQUEST >>>');
    debugLog('URL: ${options.method} ${options.baseUrl}${options.path}');
    debugLog('Headers: ${options.headers}');
    if (options.queryParameters.isNotEmpty) {
      debugLog('Query Parameters: ${options.queryParameters}');
    }
    if (options.data != null) {
      debugLog('Data: ${options.data}');
    }
    debugLog('---');
    return handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    debugLog('<<< RESPONSE <<<');
    debugLog('Status Code: ${response.statusCode}');
    debugLog('Response: ${response.data}');
    debugLog('---');
    return handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    debugLog('!!! ERROR !!!');
    debugLog('Type: ${err.type}');
    debugLog('Message: ${err.message}');
    debugLog('Status Code: ${err.response?.statusCode}');
    debugLog('---');
    return handler.next(err);
  }

  void debugLog(String message) {
    // Only log in debug mode
    assert(() {
      debugPrint(message);
      return true;
    }());
  }
}

/// Error Handling Interceptor - Formats API errors consistently
class ErrorHandlingInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    late AppException appException;

    switch (err.type) {
      case DioExceptionType.connectionTimeout:
        appException = AppException(
          message: 'Connection timeout. Please check your internet connection.',
          type: AppExceptionType.connectionTimeout,
        );
      case DioExceptionType.sendTimeout:
        appException = AppException(
          message: 'Request timeout. Please try again.',
          type: AppExceptionType.sendTimeout,
        );
      case DioExceptionType.receiveTimeout:
        appException = AppException(
          message: 'Response timeout. Please try again.',
          type: AppExceptionType.receiveTimeout,
        );
      case DioExceptionType.badResponse:
        appException = _handleResponse(err.response);
      case DioExceptionType.cancel:
        appException = AppException(
          message: 'Request cancelled.',
          type: AppExceptionType.cancel,
        );
      case DioExceptionType.badCertificate:
        appException = AppException(
          message: 'Bad certificate error.',
          type: AppExceptionType.badCertificate,
        );
      case DioExceptionType.connectionError:
        appException = AppException(
          message: 'Connection error. Please check your internet connection.',
          type: AppExceptionType.unknown,
        );
      case DioExceptionType.unknown:
        appException = AppException(
          message: err.message ?? 'Unknown error occurred',
          type: AppExceptionType.unknown,
        );
    }

    return handler.reject(err.copyWith(
      error: appException,
    ));
  }

  AppException _handleResponse(Response? response) {
    final statusCode = response?.statusCode ?? 0;

    switch (statusCode) {
      case 400:
        return AppException(
          message: 'Bad request. Please check your input.',
          type: AppExceptionType.badRequest,
        );
      case 401:
        return AppException(
          message: 'Unauthorized. Please login again.',
          type: AppExceptionType.unauthorized,
        );
      case 403:
        return AppException(
          message: 'Forbidden. Access denied.',
          type: AppExceptionType.forbidden,
        );
      case 404:
        return AppException(
          message: 'Resource not found.',
          type: AppExceptionType.notFound,
        );
      case 500:
        return AppException(
          message: 'Server error. Please try again later.',
          type: AppExceptionType.serverError,
        );
      case 503:
        return AppException(
          message: 'Service unavailable. Please try again later.',
          type: AppExceptionType.serviceUnavailable,
        );
      default:
        return AppException(
          message: 'Error: $statusCode. Please try again.',
          type: AppExceptionType.unknown,
        );
    }
  }
}

/// Custom exception class for app-wide error handling
class AppException implements Exception {
  final String message;
  final AppExceptionType type;
  final dynamic originalException;

  AppException({
    required this.message,
    required this.type,
    this.originalException,
  });

  @override
  String toString() => 'AppException: $message';
}

enum AppExceptionType {
  connectionTimeout,
  sendTimeout,
  receiveTimeout,
  badResponse,
  cancel,
  badRequest,
  unauthorized,
  forbidden,
  notFound,
  serverError,
  serviceUnavailable,
  badCertificate,
  unknown,
}
