import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../constants/api_constants.dart';

class NetworkService extends GetxService {
  final Connectivity _connectivity = Connectivity();
  late final Dio _probeDio;
  StreamSubscription<List<ConnectivityResult>>? _sub;
  Timer? _retryTimer;

  final isOnline = true.obs;
  final isChecking = false.obs;

  NetworkService() {
    _probeDio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 4),
        receiveTimeout: const Duration(seconds: 4),
        sendTimeout: const Duration(seconds: 4),
        validateStatus: (status) => status != null && status < 500,
      ),
    );
  }

  Future<NetworkService> init() async {
    await checkConnection();
    _sub = _connectivity.onConnectivityChanged.listen(_onConnectivityChanged);
    _retryTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (!isOnline.value) {
        checkConnection();
      }
    });
    return this;
  }

  Future<void> _onConnectivityChanged(List<ConnectivityResult> results) async {
    final hasTransport =
        results.isNotEmpty && results.any((r) => r != ConnectivityResult.none);
    if (!hasTransport) {
      isOnline.value = false;
      return;
    }
    await checkConnection();
  }

  /// فحص اتصال حقيقي بطلب HTTP HEAD لرابط الخادم
  Future<bool> checkConnection() async {
    if (isChecking.value) return isOnline.value;
    isChecking.value = true;
    try {
      final results = await _connectivity.checkConnectivity();
      final hasTransport =
          results.isNotEmpty && results.any((r) => r != ConnectivityResult.none);
      if (!hasTransport) {
        isOnline.value = false;
        return false;
      }

      await _probeDio.head('/');
      isOnline.value = true;
      return true;
    } catch (_) {
      isOnline.value = false;
      return false;
    } finally {
      isChecking.value = false;
    }
  }

  @override
  void onClose() {
    _sub?.cancel();
    _retryTimer?.cancel();
    _probeDio.close();
    super.onClose();
  }
}
