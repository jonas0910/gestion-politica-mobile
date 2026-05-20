import 'package:dio/dio.dart';
import '../constants/api_endpoints.dart';
import '../services/secure_storage_service.dart';

class DioClient {
  final SecureStorageService _secureStorage;
  late final Dio _dio;
  
  // Callback opcional ejecutado al recibir un 401 (Token Expirado o Invalido)
  void Function()? onUnauthorized;

  Dio get dio => _dio;

  DioClient(this._secureStorage) {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Agregar Interceptor para Tokens y Errores
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Leer token guardado en Secure Storage
          final token = await _secureStorage.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) async {
          // Si el servidor retorna 401 Unauthorized, cerramos sesión localmente
          if (error.response?.statusCode == 401) {
            await _secureStorage.deleteToken();
            if (onUnauthorized != null) {
              onUnauthorized!();
            }
          }
          return handler.next(error);
        },
      ),
    );
  }
}
