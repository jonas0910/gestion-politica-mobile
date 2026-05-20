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
      theme: AppTheme.darkTheme, // Aplicar tema formal y elegante (Obsidian Navy)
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
      body: Container(
        decoration: const BoxDecoration(
          color: AppTheme.backgroundColor,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo/Icono con efecto de elevación
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.cardColor,
                  border: Border.all(
                    color: AppTheme.primaryLightColor.withOpacity(0.15),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.verified_user_outlined,
                  size: 64,
                  color: AppTheme.primaryLightColor,
                ),
              ),
              const SizedBox(height: 32),
              
              // Título
              Text(
                'GESTIÓN POLÍTICA',
                style: GoogleFonts.outfit(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 2.0,
                ),
              ),
              const SizedBox(height: 8),
              
              // Subtítulo
              Text(
                'Iniciando canal stateless seguro...',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 48),
              
              // Spinner elegante
              const SpinKitDoubleBounce(
                color: AppTheme.primaryLightColor,
                size: 40,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
