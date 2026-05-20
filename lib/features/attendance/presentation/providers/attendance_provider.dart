import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../data/models/activity_model.dart';
import '../../data/models/attendance_model.dart';
import '../../data/repositories/attendance_repository.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/services/device_info_service.dart';

enum AttendanceRegisterStatus {
  idle,
  loadingActivity,
  activityLoaded,
  registering,
  success,
  error,
}

class AttendanceProvider extends ChangeNotifier {
  final AttendanceRepository _attendanceRepository;
  final LocationService _locationService;
  final DeviceInfoService _deviceInfoService;

  AttendanceRegisterStatus _status = AttendanceRegisterStatus.idle;
  ActivityModel? _currentActivity;
  AttendanceModel? _currentAttendance;
  
  double? _userLatitude;
  double? _userLongitude;
  double? _distanceToEvent; // En metros
  
  String? _errorMessage;

  AttendanceRegisterStatus get status => _status;
  ActivityModel? get currentActivity => _currentActivity;
  AttendanceModel? get currentAttendance => _currentAttendance;
  
  double? get userLatitude => _userLatitude;
  double? get userLongitude => _userLongitude;
  double? get distanceToEvent => _distanceToEvent;
  String? get errorMessage => _errorMessage;

  bool get isIdle => _status == AttendanceRegisterStatus.idle;
  bool get isLoadingActivity => _status == AttendanceRegisterStatus.loadingActivity;
  bool get isActivityLoaded => _status == AttendanceRegisterStatus.activityLoaded;
  bool get isRegistering => _status == AttendanceRegisterStatus.registering;
  bool get isSuccess => _status == AttendanceRegisterStatus.success;
  bool get isError => _status == AttendanceRegisterStatus.error;

  AttendanceProvider(
    this._attendanceRepository,
    this._locationService,
    this._deviceInfoService,
  );

  /// Parsea el código QR capturado por el escáner.
  /// Puede ser solo un número de ID o una URL completa como "https://dominio.com/asistencia/8".
  /// Si la extracción tiene éxito, carga la información del evento.
  Future<bool> parseAndLoadQr(String qrValue) async {
    _status = AttendanceRegisterStatus.loadingActivity;
    _errorMessage = null;
    _currentActivity = null;
    _currentAttendance = null;
    _distanceToEvent = null;
    notifyListeners();

    int? activityId;
    
    // Intentar parsear como entero directo
    activityId = int.tryParse(qrValue);

    // Si no es entero directo, buscar si es un URL y extraer el ID final
    if (activityId == null) {
      try {
        final uri = Uri.parse(qrValue);
        // Espera una estructura tipo: /asistencia/8 o /actividades/8
        final segments = uri.pathSegments;
        if (segments.isNotEmpty) {
          final lastSegment = segments.last;
          activityId = int.tryParse(lastSegment);
        }
      } catch (_) {
        // Ignorar errores de parseo y reportar QR inválido
      }
    }

    if (activityId == null) {
      _status = AttendanceRegisterStatus.error;
      _errorMessage = 'Código QR no reconocido o con formato inválido.';
      notifyListeners();
      return false;
    }

    return await loadActivityDetails(activityId);
  }

  /// Carga la actividad del backend y pre-calcula la distancia GPS del usuario.
  Future<bool> loadActivityDetails(int activityId) async {
    _status = AttendanceRegisterStatus.loadingActivity;
    _errorMessage = null;
    notifyListeners();

    try {
      // 1. Obtener información de la actividad
      final activity = await _attendanceRepository.getActivityBasic(activityId);
      _currentActivity = activity;

      // 2. Obtener posición GPS del usuario en segundo plano para validar geocerca
      try {
        final position = await _locationService.getCurrentLocation();
        _userLatitude = position.latitude;
        _userLongitude = position.longitude;

        if (activity.latitud != null && activity.longitud != null) {
          _distanceToEvent = _locationService.calculateDistanceInMetres(
            userLat: _userLatitude!,
            userLon: _userLongitude!,
            eventLat: activity.latitud!,
            eventLon: activity.longitud!,
          );
        }
      } catch (e) {
        // Si falla la ubicación (sin permisos, etc.), no bloqueamos la carga de la actividad,
        // pero se advertirá al registrar.
        _userLatitude = null;
        _userLongitude = null;
        _distanceToEvent = null;
      }

      _status = AttendanceRegisterStatus.activityLoaded;
      notifyListeners();
      return true;
    } catch (e) {
      _status = AttendanceRegisterStatus.error;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  /// Registra la asistencia (Ingreso/Salida) de forma segura.
  Future<bool> registerAttendance() async {
    if (_currentActivity == null) {
      _status = AttendanceRegisterStatus.error;
      _errorMessage = 'No hay ningún evento activo cargado.';
      notifyListeners();
      return false;
    }

    _status = AttendanceRegisterStatus.registering;
    _errorMessage = null;
    notifyListeners();

    try {
      // 1. Obtener la ubicación GPS en alta precisión actual y descartar caché
      Position position;
      try {
        position = await _locationService.getCurrentLocation();
        _userLatitude = position.latitude;
        _userLongitude = position.longitude;
      } catch (e) {
        throw Exception(e.toString());
      }

      // Re-calcular distancia
      if (_currentActivity!.latitud != null && _currentActivity!.longitud != null) {
        _distanceToEvent = _locationService.calculateDistanceInMetres(
          userLat: _userLatitude!,
          userLon: _userLongitude!,
          eventLat: _currentActivity!.latitud!,
          eventLon: _currentActivity!.longitud!,
        );

        // Pre-validación local de Geocerca (opcional pero profesional)
        if (_distanceToEvent! > _currentActivity!.radioAsistenciaMetros) {
          throw Exception(
            'Estás fuera del radio permitido para marcar tu asistencia.\n'
            'Distancia actual: ${_distanceToEvent!.toStringAsFixed(1)}m. '
            'Radio permitido: ${_currentActivity!.radioAsistenciaMetros.toStringAsFixed(0)}m.'
          );
        }
      }

      // 2. Generar o recuperar fingerprint único de hardware móvil
      final String fingerprint = await _deviceInfoService.getMobileFingerprint();

      // 3. Enviar registro de asistencia al backend
      final attendance = await _attendanceRepository.selfRegister(
        activityId: _currentActivity!.id,
        latitud: _userLatitude!,
        longitud: _userLongitude!,
        deviceFingerprint: fingerprint,
      );

      _currentAttendance = attendance;
      _status = AttendanceRegisterStatus.success;
      notifyListeners();
      return true;
    } catch (e) {
      _status = AttendanceRegisterStatus.error;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  /// Limpia el estado actual del proveedor para permitir un nuevo escaneo.
  void reset() {
    _status = AttendanceRegisterStatus.idle;
    _currentActivity = null;
    _currentAttendance = null;
    _userLatitude = null;
    _userLongitude = null;
    _distanceToEvent = null;
    _errorMessage = null;
    notifyListeners();
  }
}
