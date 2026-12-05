import '../../domain/models/usuario_autenticado.dart';

abstract class AutenticacionService {
  Stream<UsuarioAutenticado?> get cambiosDeSesion;
  Future<UsuarioAutenticado> ingresar(String correo, String contrasena);
  Future<UsuarioAutenticado> registrar(String correo, String contrasena);
  Future<void> cerrarSesion();
}
