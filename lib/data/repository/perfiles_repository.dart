import '../../domain/models/perfil_usuario.dart';
import '../../domain/models/error_autenticacion.dart';
import '../service/perfiles_service.dart';

class PerfilesRepository {
  PerfilesRepository(this._service);
  final PerfilesService _service;

  Future<void> crearCompradorSiFalta(String uid, String correo) =>
      _service.crearCompradorSiFalta(uid, correo);

  Future<PerfilUsuario> consultar(String uid) async {
    final datos = await _service.consultar(uid);
    final rol = datos?['rol'];
    if (datos == null || rol is! String || !PerfilUsuario.roles.contains(rol)) {
      throw const ErrorAutenticacion(
        'Tu cuenta no tiene un perfil válido. Contacta al equipo.',
      );
    }
    return PerfilUsuario(id: uid, rol: rol);
  }
}
