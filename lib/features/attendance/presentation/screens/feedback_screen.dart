import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/attendance_provider.dart';

class FeedbackScreen extends StatefulWidget {
  final bool isError;
  final String tipoRegistro; // "ingreso" o "salida"
  final String eventName;
  final DateTime? horaRegistro;
  final String personName;
  final String errorMessage;

  const FeedbackScreen({
    super.key,
    required this.isError,
    this.tipoRegistro = 'ingreso',
    this.eventName = '',
    this.horaRegistro,
    this.personName = '',
    this.errorMessage = '',
  });

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    
    // Configurar animación de escala para el icono central
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scaleAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.elasticOut,
    );
    _animController.forward();

    // Trigger de Haptics (Vibración Física) de Acuerdo a las Reglas de Negocio (4.4)
    _triggerFeedbackHaptics();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _triggerFeedbackHaptics() async {
    if (widget.isError) {
      // Error: Vibración fuerte y larga para alertar rechazo
      await HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 150));
      await HapticFeedback.vibrate();
    } else if (widget.tipoRegistro == 'ingreso') {
      // Ingreso: Vibración ligera de éxito
      await HapticFeedback.lightImpact();
    } else {
      // Salida: Vibración doble rápida
      await HapticFeedback.mediumImpact();
      await Future.delayed(const Duration(milliseconds: 100));
      await HapticFeedback.mediumImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Definir Colores y Contenidos de Acuerdo al Estado
    Color bgGradientStart;
    Color bgGradientEnd;
    IconData centerIcon;
    String statusTitle;
    String statusSubtitle;

    if (widget.isError) {
      bgGradientStart = const Color(0xFFDC2626); // Coral Red
      bgGradientEnd = const Color(0xFF991B1B);
      centerIcon = Icons.warning_amber_rounded;
      statusTitle = 'REGISTRO DENEGADO';
      statusSubtitle = 'Error en marcación digital';
    } else if (widget.tipoRegistro == 'ingreso') {
      bgGradientStart = const Color(0xFF059669); // Emerald Green
      bgGradientEnd = const Color(0xFF065F46);
      centerIcon = Icons.check_circle_rounded;
      statusTitle = 'INGRESO CONFIRMADO';
      statusSubtitle = '¡Bienvenido al Evento!';
    } else {
      bgGradientStart = const Color(0xFF0891B2); // Cyan Blue
      bgGradientEnd = const Color(0xFF155E75);
      centerIcon = Icons.exit_to_app_rounded;
      statusTitle = 'SALIDA CONFIRMADA';
      statusSubtitle = '¡Hasta pronto!';
    }

    final String formattedTime = widget.horaRegistro != null
        ? DateFormat('dd/MM/yyyy • hh:mm:ss a').format(widget.horaRegistro!)
        : DateFormat('dd/MM/yyyy • hh:mm:ss a').format(DateTime.now());

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [bgGradientStart, bgGradientEnd],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),

              // 1. Icono Gigante Animado
              Center(
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.18),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Icon(
                      centerIcon,
                      size: 80,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // 2. Textos de Estado
              Text(
                statusTitle,
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                statusSubtitle,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
              const SizedBox(height: 40),

              // 3. Ficha Técnica / Datos en Tarjeta Glassmorphic
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (widget.isError) ...[
                        Text(
                          'Detalle del Rechazo:',
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.errorMessage,
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            height: 1.4,
                          ),
                        ),
                      ] else ...[
                        _buildDataRow('Sujeto:', widget.personName),
                        const SizedBox(height: 12),
                        _buildDataRow('Actividad:', widget.eventName),
                        const SizedBox(height: 12),
                        _buildDataRow('Fecha/Hora:', formattedTime),
                        const SizedBox(height: 12),
                        _buildDataRow(
                          'Acción:', 
                          widget.tipoRegistro.toUpperCase(),
                          highlight: true,
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const Spacer(),

              // 4. Botón de Regresar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
                child: ElevatedButton(
                  onPressed: () {
                    // Resetear el estado del proveedor
                    Provider.of<AttendanceProvider>(context, listen: false).reset();
                    // Retornar a la pantalla de Inicio
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  style: ElevatedButton.styleFrom(
                    foregroundColor: bgGradientStart,
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 5,
                  ),
                  child: Text(
                    'Regresar a Inicio',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDataRow(String label, String value, {bool highlight = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 11,
            color: Colors.white.withOpacity(0.7),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: highlight ? FontWeight.bold : FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
