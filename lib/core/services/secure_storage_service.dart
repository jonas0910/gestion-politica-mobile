import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true, // Habilita encriptación robusta a nivel hardware en Android
    ),
  );

  static const String _tokenKey = 'auth_token';
  static const String _fingerprintKey = 'device_fingerprint';

  // Guardar token de autenticación
  Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  // Obtener token de autenticación
  Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  // Eliminar token (para logout)
  Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
  }

  // Guardar fingerprint del dispositivo
  Future<void> saveFingerprint(String fingerprint) async {
    await _storage.write(key: _fingerprintKey, value: fingerprint);
  }

  // Obtener fingerprint del dispositivo
  Future<String?> getFingerprint() async {
    return await _storage.read(key: _fingerprintKey);
  }

  // Limpiar toda la información almacenada (útil para debugs o reseteo)
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
