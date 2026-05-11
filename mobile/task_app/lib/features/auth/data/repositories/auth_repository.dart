import '../../../../core/storage/token_storage.dart';
import '../models/auth_response_model.dart';
import '../services/auth_api_service.dart';

class AuthRepository {
  final AuthApiService _service;
  final TokenStorage _storage;

  AuthRepository(this._service, this._storage);

  Future<AuthResponseModel> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final res = await _service.register(
      name: name,
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
    final model = AuthResponseModel.fromJson(res.data!);
    await _storage.write(model.token);
    return model;
  }

  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    final res = await _service.login(email: email, password: password);
    final model = AuthResponseModel.fromJson(res.data!);
    await _storage.write(model.token);
    return model;
  }

  Future<void> logout() async {
    await _service.logout();
    await _storage.delete();
  }
}
