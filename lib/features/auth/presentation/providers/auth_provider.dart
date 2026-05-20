import 'package:flutter/material.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../../../core/network/dio_client.dart';

enum AuthStatus {
  uninitialized,
  authenticating,
  authenticated,
  unauthenticated,
  error,
}

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;
  final DioClient _dioClient;

  AuthStatus _status = AuthStatus.uninitialized;
  UserModel? _currentUser;
  String? _errorMessage;

  AuthStatus get status => _status;
  UserModel? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;

  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isAuthenticating => _status == AuthStatus.authenticating;
  bool get isChecking => _status == AuthStatus.uninitialized;

  AuthProvider(this._authRepository, this._dioClient) {
    // Escuchar el evento del interceptor de Dio cuando expira/revoca el token
    _dioClient.onUnauthorized = _handleUnauthorized;
    
    // Verificar sesión al instanciar el proveedor
    checkAuth();
  }

  /// Verifica si existe un token guardado y lo valida contra el backend.
  Future<void> checkAuth() async {
    _status = AuthStatus.uninitialized;
    notifyListeners();

    try {
      final user = await _authRepository.checkSession();
      if (user != null) {
        _currentUser = user;
        _status = AuthStatus.authenticated;
      } else {
        _currentUser = null;
        _status = AuthStatus.unauthenticated;
      }
    } catch (e) {
      _currentUser = null;
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  /// Realiza el inicio de sesión con email y contraseña.
  Future<bool> login(String email, String password) async {
    _status = AuthStatus.authenticating;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await _authRepository.login(email: email, password: password);
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _currentUser = null;
      _status = AuthStatus.error;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  /// Cierra la sesión activa en el backend y limpia el estado local de la app.
  Future<void> logout() async {
    _status = AuthStatus.authenticating;
    notifyListeners();

    try {
      await _authRepository.logout();
    } catch (_) {
      // Ignoramos error en red al salir
    } finally {
      _currentUser = null;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
    }
  }

  /// Limpia los estados de error al reingresar a las pantallas.
  void clearErrors() {
    _errorMessage = null;
    if (_status == AuthStatus.error) {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  /// Manejo de la expiración automática del token
  void _handleUnauthorized() {
    _currentUser = null;
    _status = AuthStatus.unauthenticated;
    _errorMessage = 'Tu sesión ha expirado. Por favor ingresa de nuevo.';
    notifyListeners();
  }
}
