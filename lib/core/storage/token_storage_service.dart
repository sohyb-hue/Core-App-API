import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class TokenStorageService extends GetxService {
  late final GetStorage _box;

  static const _kAccess = 'access_token';
  static const _kRefresh = 'refresh_token';
  static const _kEmail = 'user_email';
  static const _kName = 'user_name';
  static const _kRole = 'user_role';

  Future<TokenStorageService> init() async {
    await GetStorage.init('ums_auth_box');
    _box = GetStorage('ums_auth_box');
    return this;
  }

  String? get accessToken => _box.read<String>(_kAccess);
  String? get refreshToken => _box.read<String>(_kRefresh);
  String? get userEmail => _box.read<String>(_kEmail);
  String? get userName => _box.read<String>(_kName);
  String? get userRole => _box.read<String>(_kRole);

  bool get isLoggedIn => accessToken != null && accessToken!.isNotEmpty;

  Future<void> saveSession({
    required String accessToken,
    String refreshToken = '',
    required String email,
    String fullName = '',
    String role = '',
  }) async {
    await _box.write(_kAccess, accessToken);
    await _box.write(_kRefresh, refreshToken);
    await _box.write(_kEmail, email);
    await _box.write(_kName, fullName);
    await _box.write(_kRole, role);
  }

  Future<void> clearSession() async => await _box.erase();
}
