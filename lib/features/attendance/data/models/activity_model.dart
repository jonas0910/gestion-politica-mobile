class ActivityModel {
  final int id;
  final String titulo;
  final String descripcion;
  final DateTime? fechaActividad;
  final bool esPublica;
  final double? latitud;
  final double? longitud;
  final double radioAsistenciaMetros;
  final String? fotoPortadaUrl;

  ActivityModel({
    required this.id,
    required this.titulo,
    required this.descripcion,
    this.fechaActividad,
    required this.esPublica,
    this.latitud,
    this.longitud,
    required this.radioAsistenciaMetros,
    this.fotoPortadaUrl,
  });

  factory ActivityModel.fromJson(Map<String, dynamic> json) {
    // Parser seguro para latitud/longitud ya que el backend puede enviarlo como string o double
    double? parseDouble(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value);
      return null;
    }

    DateTime? parseDateTime(dynamic value) {
      if (value == null) return null;
      try {
        return DateTime.parse(value.toString());
      } catch (_) {
        return null;
      }
    }

    return ActivityModel(
      id: json['id'] as int,
      titulo: json['titulo'] as String? ?? 'Evento Sin Título',
      descripcion: json['descripcion'] as String? ?? 'Sin descripción disponible.',
      fechaActividad: parseDateTime(json['fecha_actividad']),
      esPublica: json['es_publica'] is bool 
          ? json['es_publica'] as bool 
          : (json['es_publica'] == 1 || json['es_publica'] == 'true'),
      latitud: parseDouble(json['latitud']),
      longitud: parseDouble(json['longitud']),
      radioAsistenciaMetros: parseDouble(json['radio_asistencia_metros']) ?? 150.0,
      fotoPortadaUrl: json['foto_portada_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titulo': titulo,
      'descripcion': descripcion,
      'fecha_actividad': fechaActividad?.toIso8601String(),
      'es_publica': esPublica,
      'latitud': latitud,
      'longitud': longitud,
      'radio_asistencia_metros': radioAsistenciaMetros,
      'foto_portada_url': fotoPortadaUrl,
    };
  }
}
