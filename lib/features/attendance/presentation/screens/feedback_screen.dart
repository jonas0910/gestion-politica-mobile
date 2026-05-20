import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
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
      duration: const Duration(milliseconds: 500),
    );
    _scaleAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.elasticOut,
    );
    _animController.forward();

    // Trigger de Haptics (Vibración Física)
    _triggerFeedbackHaptics();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _triggerFeedbackHaptics() async {
    if (widget.isError) {
      await HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 150));
      await HapticFeedback.vibrate();
    } else if (widget.tipoRegistro == 'ingreso') {
      await HapticFeedback.lightImpact();
    } else {
      await HapticFeedback.mediumImpact();
      await Future.delayed(const Duration(milliseconds: 100));
      await HapticFeedback.mediumImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    IconData centerIcon;
    Color themeColor;
    Color tintColor;
    String statusTitle;
    String statusSubtitle;

    if (widget.isError) {
      themeColor = AppTheme.errorColor;
      tintColor = const Color(0xFFFEE2E2); // Soft Red Tint
      centerIcon = Icons.warning_amber_rounded;
      statusTitle = 'REGISTRO DENEGADO';
      statusSubtitle = 'Error en marcación digital';
    } else if (widget.tipoRegistro == 'ingreso') {
      themeColor = AppTheme.successColor;
      tintColor = const Color(0xFFDCFCE7); // Soft Green Tint
      centerIcon = Icons.check_circle_outline_rounded;
      statusTitle = 'INGRESO CONFIRMADO';
      statusSubtitle = '¡Bienvenido al evento!';
    } else {
      themeColor = AppTheme.primaryColor;
      tintColor = const Color(0xFFEFF6FF); // Soft Navy Tint
      centerIcon = Icons.exit_to_app_rounded;
      statusTitle = 'SALIDA CONFIRMADA';
      statusSubtitle = '¡Hasta pronto!';
    }

    final String formattedTime = widget.horaRegistro != null
        ? DateFormat('dd/MM/yyyy • hh:mm:ss a').format(widget.horaRegistro!)
        : DateFormat('dd/MM/yyyy • hh:mm:ss a').format(DateTime.now());

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),

                // 1. Icono Animado Minimalista y Elegante
                Center(
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: tintColor,
                        border: Border.all(
                          color: themeColor.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Icon(
                        centerIcon,
                        size: 56,
                        color: themeColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                // 2. Textos de Estado
                Text(
                  statusTitle,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  statusSubtitle,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 36),

                // 3. Ficha Técnica en Tarjeta Minimalista
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.cardColor,
                      borderRadius: BorderRadius.circular(10), // Rango 8-12px
                      border: Border.all(color: AppTheme.borderColor, width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (widget.isError) ...[
                          Text(
                            'Detalle del Rechazo:',
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                              color: AppTheme.errorColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.errorMessage,
                            style: GoogleFonts.inter(
                              color: AppTheme.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              height: 1.4,
                            ),
                          ),
                        ] else ...[
                          _buildDataRow('Sujeto:', widget.personName),
                          const SizedBox(height: 14),
                          _buildDataRow('Actividad:', widget.eventName),
                          const SizedBox(height: 14),
                          _buildDataRow('Fecha y Hora:', formattedTime),
                          const SizedBox(height: 14),
                          _buildDataRow(
                            'Acción de Registro:', 
                            widget.tipoRegistro.toUpperCase(),
                            highlight: true,
                            highlightColor: themeColor,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const Spacer(),

                // 4. Botón de Regresar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
                  child: ElevatedButton(
                    onPressed: () {
                      // Resetear el estado del proveedor
                      Provider.of<AttendanceProvider>(context, listen: false).reset();
                      // Retornar a la pantalla de Inicio
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    child: Text(
                      'Regresar a Inicio',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDataRow(
    String label, 
    String value, {
    bool highlight = false,
    Color? highlightColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 10,
            color: AppTheme.textSecondary,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
            color: highlight && highlightColor != null ? highlightColor : AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}
