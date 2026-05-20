import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/attendance_provider.dart';
import 'activity_details_screen.dart';
import 'feedback_screen.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final MobileScannerController _controller = MobileScannerController();
  bool _hasScanned = false;
  bool _isFlashOn = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) async {
    // Si ya procesamos un QR, evitamos doble lectura
    if (_hasScanned) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final barcode = barcodes.first;
    final String? qrValue = barcode.rawValue;

    if (qrValue != null && qrValue.isNotEmpty) {
      setState(() {
        _hasScanned = true;
      });

      // Detener cámara temporalmente para liberar recursos y evitar lecturas fantasmas
      await _controller.stop();

      if (!mounted) return;

      final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);
      
      // Intentar cargar la actividad con el QR escaneado
      final success = await attendanceProvider.parseAndLoadQr(qrValue);

      if (!mounted) return;

      if (success) {
        // Redirigir al usuario al paso 2: Tarjeta premium de detalles del evento
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const ActivityDetailsScreen()),
        );
      } else {
        // En caso de error de lectura/red, mostrar pantalla de error (vibrada y roja)
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => FeedbackScreen(
              isError: true,
              errorMessage: attendanceProvider.errorMessage ?? 'No se pudo leer la actividad del código QR.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Scanner de Cámara Nativo
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),

          // 2. Máscara de Superposición de Diseño (Crea el efecto de visor rectangular)
          Positioned.fill(
            child: _buildScannerOverlay(context),
          ),

          // 3. Botones Flotantes de Control (Flash, Cámara, Back)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Botón Regresar
                      CircleAvatar(
                        backgroundColor: Colors.black54,
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      
                      // Título Escáner
                      Text(
                        'ESCANEAR QR',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.0,
                          shadows: [
                            const Shadow(
                              color: Colors.black87,
                              blurRadius: 10,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(width: 40), // Balanceador visual
                    ],
                  ),
                  
                  // Botones inferiores (Cámara Switch y Flash)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 24.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Control Flash
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: Colors.black87,
                          child: IconButton(
                            icon: Icon(
                              _isFlashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                              color: _isFlashOn ? AppTheme.accentColor : Colors.white70,
                            ),
                            iconSize: 24,
                            onPressed: () async {
                              await _controller.toggleTorch();
                              setState(() {
                                _isFlashOn = !_isFlashOn;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 24),
                        
                        // Rotar Cámara
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: Colors.black87,
                          child: IconButton(
                            icon: const Icon(Icons.flip_camera_ios_rounded, color: Colors.white70),
                            iconSize: 24,
                            onPressed: () => _controller.switchCamera(),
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

  /// Dibuja la máscara con el visor central transparente y bordes verdes animados
  Widget _buildScannerOverlay(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final double scanAreaSize = size.width * 0.7;

    return Stack(
      children: [
        // Capa semi-transparente que oscurece el exterior
        ColorFiltered(
          colorFilter: ColorFilter.mode(
            Colors.black.withOpacity(0.6),
            BlendMode.srcOut,
          ),
          child: Stack(
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: Colors.black,
                  backgroundBlendMode: BlendMode.dstOut,
                ),
              ),
              // El agujero central
              Center(
                child: Container(
                  width: scanAreaSize,
                  height: scanAreaSize,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ],
          ),
        ),
        
        // El recuadro del visor (Marco con esquinas estilo premium)
        Center(
          child: SizedBox(
            width: scanAreaSize,
            height: scanAreaSize,
            child: Stack(
              children: [
                _buildCornerBorder(top: true, left: true),
                _buildCornerBorder(top: true, left: false),
                _buildCornerBorder(top: false, left: true),
                _buildCornerBorder(top: false, left: false),
                
                // Texto instructivo central
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 24.0),
                    child: Text(
                      'Alinea el código QR aquí',
                      style: GoogleFonts.inter(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCornerBorder({required bool top, required bool left}) {
    const double length = 24.0;
    const double thickness = 3.5;
    const double radius = 12.0;

    return Positioned(
      top: top ? 0 : null,
      bottom: !top ? 0 : null,
      left: left ? 0 : null,
      right: !left ? 0 : null,
      child: Container(
        width: length,
        height: length,
        decoration: BoxDecoration(
          border: Border(
            top: top 
                ? const BorderSide(color: AppTheme.successColor, width: thickness) 
                : BorderSide.none,
            bottom: !top 
                ? const BorderSide(color: AppTheme.successColor, width: thickness) 
                : BorderSide.none,
            left: left 
                ? const BorderSide(color: AppTheme.successColor, width: thickness) 
                : BorderSide.none,
            right: !left 
                ? const BorderSide(color: AppTheme.successColor, width: thickness) 
                : BorderSide.none,
          ),
          borderRadius: BorderRadius.only(
            topLeft: top && left ? const Radius.circular(radius) : Radius.zero,
            topRight: top && !left ? const Radius.circular(radius) : Radius.zero,
            bottomLeft: !top && left ? const Radius.circular(radius) : Radius.zero,
            bottomRight: !top && !left ? const Radius.circular(radius) : Radius.zero,
          ),
        ),
      ),
    );
  }
}
