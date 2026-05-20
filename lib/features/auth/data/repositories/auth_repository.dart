import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../models/user_model.dart';

class AuthRepository {
  final DioClient _dioClient;
  final SecureStorageService _secureStorage;

  AuthRepository(this._dioClient, this._secureStorage);

  /// Inicia sesión enviando credenciales al backend.
  /// Guarda el token devuelto en SecureStorage para solicitudes futuras.
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dioClient.dio.post(
        ApiEndpoints.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      final data = response.data as Map<String, dynamic>;
      final token = data['token'] as String;
      final userJson = data['user'] as Map<String, dynamic>;

      // 1. Guardar token en el almacenamiento seguro
      await _secureStorage.saveToken(token);

      // 2. Retornar el usuario parseado
      return UserModel.fromJson(userJson);
    } on DioException catch (e) {
      final message = e.response?.data['message'] ?? 'Error al iniciar sesión.';
      throw Exception(message);
    } catch (e) {
      throw Exception('Error inesperado de red.');
    }
  }

  /// Cierra la sesión enviando una petición protegida al backend
  /// e invalidando el token localmente en SecureStorage.
  Future<void> logout() async {
    try {
      // Intentar avisar al backend de la revocación del token
      await _dioClient.dio.post(ApiEndpoints.logout);
    } catch (_) {
      // Ignorar errores del backend al desloguearse (para asegurar salida offline)
    } finally {
      // Eliminar el token del dispositivo de forma segura
      await _secureStorage.deleteToken();
    }
  }

  /// Verifica si hay una sesión activa y la valida con el endpoint /me.
  /// Retorna el UserModel si la sesión es válida, o lanza una excepción en caso contrario.
  Future<UserModel?> checkSession() async {
    final token = await _secureStorage.getToken();
    if (token == null || token.isEmpty) {
      return null;
    }

    try {
      final response = await _dioClient.dio.get(ApiEndpoints.me);
      final data = response.data as Map<String, dynamic>;
      final userJson = data['user'] as Map<String, dynamic>;
      return UserModel.fromJson(userJson);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        // Interceptor ya limpia el token, retornamos null para indicar desautenticado
        return null;
      }
      rethrow;
    } catch (e) {
      // Si hay un error de red pero tenemos el token guardado,
      // en un entorno real podríamos dejar pasar al usuario en modo offline,
      // pero para este flujo estricto requerimos validación en línea.
      return null;
    }
  }
}
