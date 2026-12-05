import '../../domain/models/perfil_usuario.dart';

/// Copia de presentación; nunca acredita permisos para escribir en Firebase.
abstract interface class PerfilLocalService {
  Future<PerfilUsuario?> leer(String uid);
  Future<void> guardar(PerfilUsuario perfil);
  Future<void> borrar(String uid);
}
