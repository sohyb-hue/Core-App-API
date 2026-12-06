import '../../../core/constants/api_constants.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/token_storage_service.dart';
import 'auth_models.dart';

class AuthRepository {
  final DioClient _client;
  final TokenStorageService _storage;

  AuthRepository(this._client, this._storage);

  Future<AuthResponseModel> register({
    required String fullName,
    required String email,
    required String password,
    String role = 'Admin',
  }) async {
    final body = RegisterRequestModel(
      fullName: fullName,
      email: email,
      password: password,
      role: role,
    ).toJson();
    final res = await _client.dio.post(ApiConstants.register, data: body);
    final authRes = AuthResponseModel.fromJson(
      res.data as Map<String, dynamic>,
    );
    await _storage.saveSession(
      accessToken: authRes.token,
      email: authRes.email,
      fullName: authRes.fullName,
      role: authRes.role,
    );
    return authRes;
  }

  Future<AuthResponseModel> login(String email, String password) async {
    final body = LoginRequestModel(email: email, password: password).toJson();
    final res = await _client.dio.post(ApiConstants.login, data: body);
    final authRes = AuthResponseModel.fromJson(
      res.data as Map<String, dynamic>,
    );
    await _storage.saveSession(
      accessToken: authRes.token,
      email: authRes.email,
      fullName: authRes.fullName,
      role: authRes.role,
    );
    return authRes;
  }

  Future<void> logout() async => await _storage.clearSession();
}
