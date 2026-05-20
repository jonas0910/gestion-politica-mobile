class SubjectModel {
  final int id;
  final String nombreCompleto;
  final String dni;

  SubjectModel({
    required this.id,
    required this.nombreCompleto,
    required this.dni,
  });

  factory SubjectModel.fromJson(Map<String, dynamic> json) {
    return SubjectModel(
      id: json['id'] as int,
      nombreCompleto: json['nombre_completo'] as String? ?? 'N/A',
      dni: json['dni'] as String? ?? 'N/A',
    );
  }
}

class AttendanceModel {
  final int id;
  final int actividadId;
  final int sujetoId;
  final String tipoRegistro; // "ingreso" o "salida"
  final DateTime? horaAsistencia;
  final DateTime? horaSalida;
  final String metodoRegistro;
  final String? deviceFingerprint;
  final SubjectModel? sujeto;

  AttendanceModel({
    required this.id,
    required this.actividadId,
    required this.sujetoId,
    required this.tipoRegistro,
    this.horaAsistencia,
    this.horaSalida,
    required this.metodoRegistro,
    this.deviceFingerprint,
    this.sujeto,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json, String tipo) {
    final data = json['data'] as Map<String, dynamic>;

    DateTime? parseDateTime(dynamic value) {
      if (value == null) return null;
      try {
        return DateTime.parse(value.toString());
      } catch (_) {
        return null;
      }
    }

    return AttendanceModel(
      id: data['id'] as int,
      actividadId: data['actividad_id'] as int,
      sujetoId: data['sujeto_id'] as int,
      tipoRegistro: tipo, // "ingreso" o "salida" que viene en la raíz de la respuesta
      horaAsistencia: parseDateTime(data['hora_asistencia']),
      horaSalida: parseDateTime(data['hora_salida']),
      metodoRegistro: data['metodo_registro'] as String? ?? 'qr_self_service',
      deviceFingerprint: data['device_fingerprint'] as String?,
      sujeto: data['sujeto'] != null 
          ? SubjectModel.fromJson(data['sujeto'] as Map<String, dynamic>)
          : null,
    );
  }
}
