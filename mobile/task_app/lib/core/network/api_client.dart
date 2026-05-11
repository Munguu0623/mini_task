import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../constants/api_constants.dart';
import '../network/api_exception.dart';
import '../storage/token_storage.dart';

final navigatorKey = GlobalKey<NavigatorState>();

class ApiClient {
  late final Dio dio;

  ApiClient(TokenStorage tokenStorage) {
    dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ));

    dio.interceptors.add(_AuthInterceptor(tokenStorage));
    dio.interceptors.add(_ErrorInterceptor(tokenStorage));
  }
}

class _AuthInterceptor extends Interceptor {
  final TokenStorage _storage;

  _AuthInterceptor(this._storage);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storage.read();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}

class _ErrorInterceptor extends Interceptor {
  final TokenStorage _storage;

  _ErrorInterceptor(this._storage);

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final statusCode = err.response?.statusCode ?? 0;
    final data = err.response?.data;

    if (statusCode == 401) {
      await _storage.delete();
      final context = navigatorKey.currentContext;
      if (context != null && context.mounted) {
        GoRouter.of(context).go('/login');
      }
      handler.reject(DioException(
        requestOptions: err.requestOptions,
        error: ApiException('Нэвтрэх нэр эсвэл нууц үг буруу байна. Дахин нэвтэрнэ үү.', 401),
      ));
      return;
    }

    if (statusCode == 422 && data is Map) {
      final errors = data['errors'] as Map<String, dynamic>?;
      final fieldErrors = errors?.map(
        (k, v) => MapEntry(k, List<String>.from(v as List)),
      );
      final firstMsg = fieldErrors?.values.first.first ?? data['message'] ?? 'Талбаруудын шалгалт амжилтгүй боллоо.';
      handler.reject(DioException(
        requestOptions: err.requestOptions,
        error: ApiException(firstMsg, 422, fieldErrors: fieldErrors),
      ));
      return;
    }

    final message = _messageForStatus(statusCode, data);
    handler.reject(DioException(
      requestOptions: err.requestOptions,
      error: ApiException(message, statusCode),
    ));
  }

  String _messageForStatus(int code, dynamic data) {
    if (code == 403) return 'Хандах эрх байхгүй.';
    if (code == 404) return 'Өгөгдөл олдсонгүй.';
    if (code >= 500) return 'Серверийн алдаа гарлаа. Дахин оролдоно уу.';
    if (code == 0) return 'Интернэт холболт байхгүй байна.';
    return (data is Map ? data['message'] : null) ?? 'Алдаа гарлаа. Дахин оролдоно уу.';
  }
}
