import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/activity_model.dart';
import '../models/attendance_model.dart';

class AttendanceRepository {
  final DioClient _dioClient;

  AttendanceRepository(this._dioClient);

  /// Obtiene los datos básicos de una actividad mediante su ID.
  /// Endpoint Público: /api/public/actividades/{id}/basico
  Future<ActivityModel> getActivityBasic(int activityId) async {
    try {
      final response = await _dioClient.dio.get(
        ApiEndpoints.activityBasic(activityId),
      );

      final body = response.data as Map<String, dynamic>;
      if (body['status'] == 'success' && body['data'] != null) {
        return ActivityModel.fromJson(body['data'] as Map<String, dynamic>);
      } else {
        throw Exception('No se pudo encontrar la información del evento.');
      }
    } on DioException catch (e) {
      final message = e.response?.data['message'] ?? 'Error al obtener datos del evento.';
      throw Exception(message);
    } catch (e) {
      throw Exception('Error inesperado al conectar con el servidor.');
    }
  }

  /// Realiza el auto-registro de asistencia (Ingreso/Salida automático) mediante GPS y QR.
  /// Endpoint Protegido: POST /api/actividades/{id}/asistencias/self-register
  Future<AttendanceModel> selfRegister({
    required int activityId,
    required double latitud,
    required double longitud,
    required String deviceFingerprint,
  }) async {
    try {
      final response = await _dioClient.dio.post(
        ApiEndpoints.selfRegister(activityId),
        data: {
          'latitud_usuario': latitud,
          'longitud_usuario': longitud,
          'browser_fingerprint': deviceFingerprint,
        },
      );

      final body = response.data as Map<String, dynamic>;
      
      if (body['status'] == 'success') {
        final tipo = body['tipo'] as String? ?? 'ingreso';
        return AttendanceModel.fromJson(body, tipo);
      } else {
        throw Exception(body['message'] ?? 'No se pudo registrar la asistencia.');
      }
    } on DioException catch (e) {
      // Manejar códigos de error específicos (403: Geocerca/Dispositivo, 422: Límite)
      final body = e.response?.data;
      if (body != null && body is Map && body.containsKey('message')) {
        throw Exception(body['message']);
      }
      throw Exception('Error de conexión al registrar asistencia. Intenta nuevamente.');
    } catch (e) {
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }
}
