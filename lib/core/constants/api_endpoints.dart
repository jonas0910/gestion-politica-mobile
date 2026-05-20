class ApiEndpoints {
  // =========================================================================
  // 🌐 CONFIGURACIÓN DEL SERVIDOR BACKEND
  // =========================================================================
  // Cambia esta URL por la dirección de tu servidor backend.
  // - Para pruebas en Android Emulator con backend local (localhost): usa 'http://10.0.2.2:8000'
  // - Para pruebas en iOS Simulator con backend local (localhost): usa 'http://localhost:8000'
  // - Para pruebas en dispositivo físico: usa la IP de tu computadora, ej. 'http://192.168.1.100:8000'
  // - Para producción: usa tu dominio con HTTPS, ej. 'https://api.gestionpolitica.com'
  static const String baseUrl = 'http://79.143.191.165:8080';

  // =========================================================================
  // 🔑 RUTAS DE AUTENTICACIÓN
  // =========================================================================
  static const String login = '/api/login';
  static const String logout = '/api/logout';
  static const String me = '/api/me';

  // =========================================================================
  // 📋 RUTAS DE ASISTENCIA / ACTIVIDADES
  // =========================================================================
  // Obtiene información básica de una actividad (público)
  static String activityBasic(int activityId) =>
      '/api/public/actividades/$activityId/basico';

  // Registra asistencia de ingreso o salida de forma inteligente
  static String selfRegister(int activityId) =>
      '/api/actividades/$activityId/asistencias/self-register';
}
