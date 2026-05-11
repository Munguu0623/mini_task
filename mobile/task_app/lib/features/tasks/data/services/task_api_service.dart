import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/api_response.dart';

class TaskApiService {
  final Dio _dio;

  TaskApiService(ApiClient client) : _dio = client.dio;

  Future<ApiResponse<Map<String, dynamic>>> index({int page = 1}) =>
      _request(() => _dio.get(ApiConstants.tasks, queryParameters: {'page': page}));

  Future<ApiResponse<Map<String, dynamic>>> store(Map<String, dynamic> data) =>
      _request(() => _dio.post(ApiConstants.tasks, data: data));

  Future<ApiResponse<Map<String, dynamic>>> show(int id) =>
      _request(() => _dio.get('${ApiConstants.tasks}/$id'));

  Future<ApiResponse<Map<String, dynamic>>> update(
    int id,
    Map<String, dynamic> data,
  ) =>
      _request(() => _dio.put('${ApiConstants.tasks}/$id', data: data));

  Future<ApiResponse<Map<String, dynamic>>> destroy(int id) =>
      _request(() => _dio.delete('${ApiConstants.tasks}/$id'));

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
