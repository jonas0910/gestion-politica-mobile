import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:uuid/uuid.dart';
import 'secure_storage_service.dart';

class DeviceInfoService {
  final SecureStorageService _secureStorage;

  DeviceInfoService(this._secureStorage);

  /// Genera y obtiene de forma persistente y segura el identificador único del hardware móvil.
  /// Implementación robusta recomendada por la guía de la API como escudo "Anti-Amigo".
  Future<String> getMobileFingerprint() async {
    // 1. Intentar obtener el UUID guardado en Secure Storage
    String? deviceUuid = await _secureStorage.getFingerprint();

    if (deviceUuid == null || deviceUuid.isEmpty) {
      final deviceInfo = DeviceInfoPlugin();
      
      try {
        if (Platform.isAndroid) {
          final androidInfo = await deviceInfo.androidInfo;
          // androidInfo.id es el UUID persistente único de la placa del dispositivo Android
          deviceUuid = androidInfo.id;
        } else if (Platform.isIOS) {
          final iosInfo = await deviceInfo.iosInfo;
          // iosInfo.identifierForVendor es el UUID seguro provisto por Apple (Vendor)
          deviceUuid = iosInfo.identifierForVendor;
        }
      } catch (e) {
        // En caso de error o restricción en hardware antiguo, se genera un UUID seguro fallback
        deviceUuid = const Uuid().v4();
      }

      // Fallback secundario
      if (deviceUuid == null || deviceUuid.trim().isEmpty) {
        deviceUuid = const Uuid().v4();
      }

      // 2. Guardar en el almacenamiento seguro encriptado
      await _secureStorage.saveFingerprint(deviceUuid);
    }

    return 'mobile_native_$deviceUuid';
  }
}
