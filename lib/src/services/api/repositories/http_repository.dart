import 'package:dio/dio.dart';
import '../interceptors/auth_interceptor.dart';
import '../models/api_exception.dart';
import '../utils/api_error_handler.dart';
import '../utils/api_response_handler.dart';

class HttpRepository {
  final Dio _dio;

  HttpRepository({required Dio dio}) : _dio = dio;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool requiresAuth = true,
  }) async {
    try {
      final options = _buildOptions(requiresAuth: requiresAuth);
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
      );
      return ApiResponseHandler.handle(response.data, response.statusCode!);
    } on DioException catch (e) {
      throw ApiErrorHandler.handle(e);
    } on ApiException {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) async {
    try {
      final options = _buildOptions(requiresAuth: requiresAuth);
      final response = await _dio.post(path, data: body, options: options);
      return ApiResponseHandler.handle(response.data, response.statusCode!);
    } on DioException catch (e) {
      throw ApiErrorHandler.handle(e);
    } on ApiException {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) async {
    try {
      final options = _buildOptions(requiresAuth: requiresAuth);
      final response = await _dio.put(path, data: body, options: options);
      return ApiResponseHandler.handle(response.data, response.statusCode!);
    } on DioException catch (e) {
      throw ApiErrorHandler.handle(e);
    } on ApiException {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) async {
    try {
      final options = _buildOptions(requiresAuth: requiresAuth);
      final response = await _dio.patch(path, data: body, options: options);
      return ApiResponseHandler.handle(response.data, response.statusCode!);
    } on DioException catch (e) {
      throw ApiErrorHandler.handle(e);
    } on ApiException {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> delete(
    String path, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) async {
    try {
      final options = _buildOptions(requiresAuth: requiresAuth);
      final response = await _dio.delete(path, data: body, options: options);
      return ApiResponseHandler.handle(response.data, response.statusCode!);
    } on DioException catch (e) {
      throw ApiErrorHandler.handle(e);
    } on ApiException {
      rethrow;
    }
  }

  /// The token itself is added by `AuthInterceptor`, the only reader of the
  /// session; this only says whether the call may carry it.
  Options _buildOptions({required bool requiresAuth}) => Options(
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        extra: {AuthInterceptor.requiresAuthKey: requiresAuth},
      );
}
