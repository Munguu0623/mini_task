import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/api_response.dart';

class AuthApiService {
  final Dio _dio;

  AuthApiService(ApiClient client) : _dio = client.dio;

  Future<ApiResponse<Map<String, dynamic>>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) =>
      _request(() => _dio.post(ApiConstants.register, data: {
            'name': name,
            'email': email,
            'password': password,
            'password_confirmation': passwordConfirmation,
          }));

  Future<ApiResponse<Map<String, dynamic>>> login({
    required String email,
    required String password,
  }) =>
      _request(() => _dio.post(ApiConstants.login, data: {
            'email': email,
            'password': password,
          }));

  Future<ApiResponse<Map<String, dynamic>>> logout() =>
      _request(() => _dio.post(ApiConstants.logout));

  Future<ApiResponse<Map<String, dynamic>>> _request(
    Future<Response> Function() call,
  ) async {
    try {
      final res = await call();
      final body = res.data as Map<String, dynamic>;
      return ApiResponse(
        success: body['success'] as bool,
        message: body['message'] as String? ?? '',
        data: body,
      );
    } on DioException catch (e) {
      throw e.error is ApiException
          ? e.error as ApiException
          : ApiException(e.message ?? 'Request failed.', e.response?.statusCode ?? 0);
    }
  }
}
