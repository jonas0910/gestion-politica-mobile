import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

// Core Imports
import 'core/theme/app_theme.dart';
import 'core/services/secure_storage_service.dart';
import 'core/services/device_info_service.dart';
import 'core/services/location_service.dart';
import 'core/network/dio_client.dart';

// Auth Feature
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/auth/presentation/screens/login_screen.dart';

// Attendance Feature
import 'features/attendance/data/repositories/attendance_repository.dart';
import 'features/attendance/presentation/providers/attendance_provider.dart';
import 'features/attendance/presentation/screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Instanciar Servicios Globales Core (Singletons Locales)
  final secureStorage = SecureStorageService();
  final deviceInfo = DeviceInfoService(secureStorage);
  final location = LocationService();

  // 2. Instanciar Cliente de Red Configurado (Dio)
  final dioClient = DioClient(secureStorage);

  // 3. Instanciar Repositorios
  final authRepository = AuthRepository(dioClient, secureStorage);
  final attendanceRepository = AttendanceRepository(dioClient);

  runApp(
    MultiProvider(
      providers: [
        // Proveedor de Autenticación
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authRepository, dioClient),
        ),
        // Proveedor de Asistencia / Geofencing
        ChangeNotifierProvider(
          create: (_) => AttendanceProvider(attendanceRepository, location, deviceInfo),
        ),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestión Política Asistencia',
      theme: AppTheme.lightTheme, // Aplicar tema formal y elegante (Minimalist Off-White)
      debugShowCheckedModeBanner: false,
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          switch (auth.status) {
            case AuthStatus.uninitialized:
              return const SplashScreen(); // Pantalla de Carga Inicial WOW
            case AuthStatus.authenticated:
              return const HomeScreen();
            case AuthStatus.unauthenticated:
            case AuthStatus.error:
            case AuthStatus.authenticating:
            default:
              return const LoginScreen();
          }
        },
      ),
    );
  }
}

/// Pantalla Splash Premium de carga inicial que verifica tokens locales
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icono / Isotipo Minimalista con Borde Delgado
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.cardColor,
                border: Border.all(
                  color: AppTheme.borderColor,
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.verified_user_outlined,
                size: 48,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 24),
            
            // Título Principal
            Text(
              'GESTIÓN POLÍTICA',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
                letterSpacing: 2.0,
              ),
            ),
            const SizedBox(height: 6),
            
            // Subtítulo
            Text(
              'Iniciando sesión segura...',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w400,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 36),
            
            // Spinner minimalista y sutil
            const SpinKitDoubleBounce(
              color: AppTheme.primaryColor,
              size: 32,
            ),
          ],
        ),
      ),
    );
  }
}
