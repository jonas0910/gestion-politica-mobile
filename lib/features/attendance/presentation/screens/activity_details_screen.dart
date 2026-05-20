import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/attendance_provider.dart';
import 'feedback_screen.dart';

class ActivityDetailsScreen extends StatefulWidget {
  const ActivityDetailsScreen({super.key});

  @override
  State<ActivityDetailsScreen> createState() => _ActivityDetailsScreenState();
}

class _ActivityDetailsScreenState extends State<ActivityDetailsScreen> {
  
  Future<void> _submitAttendance() async {
    final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);
    final success = await attendanceProvider.registerAttendance();

    if (!mounted) return;

    if (success) {
      final record = attendanceProvider.currentAttendance;
      // Redirigir al feedback
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => FeedbackScreen(
            isError: false,
            tipoRegistro: record?.tipoRegistro ?? 'ingreso',
            eventName: attendanceProvider.currentActivity?.titulo ?? 'Evento',
            horaRegistro: record?.tipoRegistro == 'salida' 
                ? record?.horaSalida 
                : record?.horaAsistencia,
            personName: record?.sujeto?.nombreCompleto ?? 'Simpatizante',
          ),
        ),
      );
    } else {
      // Redirigir al feedback de error
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => FeedbackScreen(
            isError: true,
            errorMessage: attendanceProvider.errorMessage ?? 'No se pudo completar el registro.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final attendanceProvider = Provider.of<AttendanceProvider>(context);
    final activity = attendanceProvider.currentActivity;
    final distance = attendanceProvider.distanceToEvent;
    
    if (activity == null) {
      return Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          title: Text(
            'DETALLES',
            style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 14, letterSpacing: 0.5),
          ),
        ),
        body: Center(
          child: Text(
            'No hay información de actividad.',
            style: GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 13),
          ),
        ),
      );
    }

    final String formattedDate = activity.fechaActividad != null
        ? DateFormat('dd/MM/yyyy • hh:mm a').format(activity.fechaActividad!)
        : 'Fecha pendiente';

    // Determinar estado de la geocerca
    final bool hasGeofence = activity.latitud != null && activity.longitud != null;
    final bool isWithinRadius = distance != null && distance <= activity.radioAsistenciaMetros;
    final bool isLocationError = hasGeofence && distance == null;
    final bool isTooFar = hasGeofence && distance != null && distance > activity.radioAsistenciaMetros;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'CONFIRMACIÓN',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            letterSpacing: 1.5,
            color: AppTheme.textPrimary,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, size: 20),
          onPressed: () {
            attendanceProvider.reset();
            Navigator.pop(context);
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Cabecera visual del local / Banner Minimalista
                  Container(
                    height: 140,
                    decoration: BoxDecoration(
                      color: AppTheme.cardColor,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppTheme.borderColor,
                        width: 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Opacity(
                              opacity: 0.08,
                              child: Image.network(
                                activity.fotoPortadaUrl ?? 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=500',
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.event_seat_outlined,
                                  size: 48,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEFF6FF), // Soft Navy Tint
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    activity.esPublica ? 'PÚBLICO' : 'INTERNO',
                                    style: GoogleFonts.inter(
                                      color: AppTheme.primaryColor,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  activity.titulo,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textPrimary,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 2. Información del evento en Tarjeta Premium Minimalista
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.cardColor,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.borderColor, width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_outlined, size: 14, color: AppTheme.primaryColor),
                            const SizedBox(width: 8),
                            Text(
                              formattedDate,
                              style: GoogleFonts.inter(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(color: AppTheme.borderColor, height: 1),
                        const SizedBox(height: 12),
                        Text(
                          'Detalles de la reunión:',
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          activity.descripcion,
                          style: GoogleFonts.inter(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                            height: 1.4,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 3. Indicador de Geocerca (UI Minimalista)
                  Text(
                    'Verificación de Localización',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  
                  if (!hasGeofence)
                    _buildGeofencePanel(
                      icon: Icons.check_circle_outline_rounded,
                      color: AppTheme.successColor,
                      tintColor: const Color(0xFFDCFCE7), // Soft Green Tint
                      title: 'Geocerca Desactivada',
                      description: 'Este evento no tiene coordenadas restringidas. Se registrará la asistencia sin validar GPS.',
                    )
                  else if (isWithinRadius)
                    _buildGeofencePanel(
                      icon: Icons.location_on_rounded,
                      color: AppTheme.primaryColor,
                      tintColor: const Color(0xFFEFF6FF), // Soft Blue Tint
                      title: 'Ubicación Validada',
                      description: 'Estás a solo ${distance?.toStringAsFixed(1)} metros del local.\n'
                          'Límite de tolerancia permitido: ${activity.radioAsistenciaMetros.toStringAsFixed(0)} metros.',
                    )
                  else if (isTooFar)
                    _buildGeofencePanel(
                      icon: Icons.dangerous_outlined,
                      color: AppTheme.errorColor,
                      tintColor: const Color(0xFFFEE2E2), // Soft Red Tint
                      title: 'Fuera de Rango',
                      description: 'Tu celular está a ${distance?.toStringAsFixed(1)} metros del local.\n'
                          'Debes estar a menos de ${activity.radioAsistenciaMetros.toStringAsFixed(0)} metros para marcar asistencia.',
                    )
                  else if (isLocationError)
                    _buildGeofencePanel(
                      icon: Icons.location_off_outlined,
                      color: AppTheme.errorColor,
                      tintColor: const Color(0xFFFEE2E2),
                      title: 'GPS Inaccesible',
                      description: 'No pudimos capturar tus coordenadas actuales.\n'
                          'Por favor activa tu GPS en Alta Precisión e intenta de nuevo.',
                    ),

                  const SizedBox(height: 40),

                  // 4. Botón de Confirmación Principal
                  ElevatedButton(
                    onPressed: (attendanceProvider.isRegistering || isTooFar || isLocationError)
                        ? null 
                        : _submitAttendance,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isTooFar ? Colors.grey[300] : AppTheme.primaryColor,
                      foregroundColor: isTooFar ? Colors.grey[600] : Colors.white,
                    ),
                    child: attendanceProvider.isRegistering
                        ? const SpinKitThreeBounce(
                            color: Colors.white,
                            size: 20,
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.check_circle_outline_rounded, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                isTooFar 
                                    ? 'Acércate al local para marcar' 
                                    : 'Confirmar Mi Asistencia',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGeofencePanel({
    required IconData icon,
    required Color color,
    required Color tintColor,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tintColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.15), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: color == AppTheme.primaryColor ? AppTheme.textPrimary : color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                    height: 1.4,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
