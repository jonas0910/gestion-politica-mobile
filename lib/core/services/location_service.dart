import 'package:geolocator/geolocator.dart';

class LocationService {
  /// Obtiene la posición GPS actual del dispositivo móvil en alta precisión.
  /// Implementación robusta recomendada por la guía de la API:
  /// - Solicita alta precisión (LocationAccuracy.high).
  /// - No utiliza coordenadas en caché obsoletas.
  Future<Position> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // 1. Verificar si el servicio de ubicación está activo
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationServiceDisabledException();
    }

    // 2. Comprobar y solicitar permisos de ubicación
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw 'Permiso de ubicación denegado.';
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw 'Los permisos de ubicación están permanentemente denegados. Habilítalos en la configuración de tu teléfono.';
    }

    // 3. Capturar coordenadas con precisión fina y descartar caché (timeLimit opcional)
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high, // Precisión fina recomendada
    );
  }

  /// Calcula la distancia en metros entre la ubicación del usuario y la del evento.
  /// Ayuda a pre-validar localmente si el usuario está cerca.
  double calculateDistanceInMetres({
    required double userLat,
    required double userLon,
    required double eventLat,
    required double eventLon,
  }) {
    return Geolocator.distanceBetween(userLat, userLon, eventLat, eventLon);
  }
}
