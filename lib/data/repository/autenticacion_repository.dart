import '../../domain/models/error_autenticacion.dart';
import '../../domain/models/usuario_autenticado.dart';
import '../service/autenticacion_service.dart';

class AutenticacionRepository {
  AutenticacionRepository(this._service);
  final AutenticacionService _service;

  Stream<UsuarioAutenticado?> get cambiosDeSesion => _service.cambiosDeSesion;

  String _validar(String correo, String contrasena) {
    final normalizado = correo.trim();
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(normalizado)) {
      throw const ErrorAutenticacion('Ingresa un correo válido.');
    }
    if (contrasena.isEmpty) {
      throw const ErrorAutenticacion('Ingresa tu contraseña.');
    }
    return normalizado;
  }

  Future<UsuarioAutenticado> ingresar(String correo, String contrasena) async {
    final normalizado = _validar(correo, contrasena);
    // Nunca recortar o guardar la contraseña: sus espacios pueden ser válidos.
    return _service.ingresar(normalizado, contrasena);
  }

  Future<UsuarioAutenticado> registrar(String correo, String contrasena) async {
    final normalizado = _validar(correo, contrasena);
    if (contrasena.length < 6) {
      throw const ErrorAutenticacion('Usa al menos 6 caracteres.');
    }
    return _service.registrar(normalizado, contrasena);
  }

  Future<void> cerrarSesion() => _service.cerrarSesion();
}
