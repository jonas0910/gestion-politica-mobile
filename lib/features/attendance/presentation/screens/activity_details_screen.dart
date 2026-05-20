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
      // Redirigir al feedback con colores y haptics específicos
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
        appBar: AppBar(title: const Text('Detalles')),
        body: const Center(child: Text('No hay información de actividad.')),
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
      appBar: AppBar(
        title: Text(
          'CONFIRMACIÓN',
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () {
            attendanceProvider.reset();
            Navigator.pop(context);
          },
        ),
      ),
      body: Stack(
        children: [
          // Fondo
          Positioned.fill(
            child: Container(
              color: AppTheme.backgroundColor,
            ),
          ),
          
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Cabecera visual del local / Banner
                  Container(
                    height: 140,
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Opacity(
                              opacity: 0.15,
                              child: Image.network(
                                activity.fotoPortadaUrl ?? 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=500',
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.event_seat_outlined,
                                  size: 100,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.accentColor,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  activity.esPublica ? 'PÚBLICO' : 'INTERNO',
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                activity.titulo,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.outfit(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 2. Información del evento en Tarjeta Premium
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF334155)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_outlined, size: 16, color: AppTheme.primaryLightColor),
                            const SizedBox(width: 8),
                            Text(
                              formattedDate,
                              style: GoogleFonts.inter(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(color: Color(0xFF334155)),
                        const SizedBox(height: 12),
                        Text(
                          'Detalles de la reunión:',
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppTheme.primaryLightColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          activity.descripcion,
                          style: GoogleFonts.inter(
                            color: AppTheme.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 3. Indicador de Geocerca (WOW UI)
                  Text(
                    'Verificación de Localización',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  if (!hasGeofence)
                    _buildGeofencePanel(
                      icon: Icons.check_circle_outline,
                      color: AppTheme.successColor,
                      title: 'Geocerca Desactivada',
                      description: 'Este evento no tiene coordenadas restringidas. Se registrará la asistencia sin validar GPS.',
                    )
                  else if (isWithinRadius)
                    _buildGeofencePanel(
                      icon: Icons.location_on_rounded,
                      color: AppTheme.successColor,
                      title: 'Ubicación Validada',
                      description: 'Estás a solo ${distance?.toStringAsFixed(1)} metros del local.\n'
                          'Límite de tolerancia permitido: ${activity.radioAsistenciaMetros.toStringAsFixed(0)} metros.',
                    )
                  else if (isTooFar)
                    _buildGeofencePanel(
                      icon: Icons.dangerous_outlined,
                      color: AppTheme.errorColor,
                      title: 'Fuera de Rango',
                      description: 'Tu celular está a ${distance?.toStringAsFixed(1)} metros del local.\n'
                          'Debes estar a menos de ${activity.radioAsistenciaMetros.toStringAsFixed(0)} metros para marcar ingreso o salida.',
                    )
                  else if (isLocationError)
                    _buildGeofencePanel(
                      icon: Icons.location_off_outlined,
                      color: AppTheme.accentColor,
                      title: 'GPS Inaccesible',
                      description: 'No pudimos capturar tus coordenadas actuales de forma fina.\n'
                          'Por favor activa tu GPS en Alta Precisión e intenta de nuevo.',
                    ),

                  const SizedBox(height: 48),

                  // 4. Botón de Confirmación Principal
                  ElevatedButton(
                    onPressed: (attendanceProvider.isRegistering || isTooFar || isLocationError)
                        ? null 
                        : _submitAttendance,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      backgroundColor: isTooFar ? Colors.grey : AppTheme.primaryColor,
                      shadowColor: AppTheme.primaryColor.withOpacity(isTooFar ? 0.0 : 0.4),
                      elevation: isTooFar ? 0 : 8,
                    ),
                    child: attendanceProvider.isRegistering
                        ? const SpinKitThreeBounce(
                            color: Colors.white,
                            size: 24,
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.check_circle, size: 20),
                              const SizedBox(width: 10),
                              Text(
                                isTooFar 
                                    ? 'Acércate al local para marcar' 
                                    : 'Confirmar Mi Asistencia',
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGeofencePanel({
    required IconData icon,
    required Color color,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3), width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: color,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.85),
                    height: 1.4,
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

// Extensión para simplificar colores con opacidad y evitar nulos
extension ColorsTextExtension on Color {
  Color? withOpacityOrNull(double opacity) {
    try {
      return withOpacity(opacity);
    } catch (_) {
      return null;
    }
  }
}
extension SafeOpacity on Color {
  Color? whiteEfficacy(double scale) => withOpacityOrNull(scale);
}
