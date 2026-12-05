import 'package:sqflite_common/sqlite_api.dart';

import '../../../domain/models/perfil_usuario.dart';
import '../perfil_local_service.dart';

class PerfilSqliteService implements PerfilLocalService {
  PerfilSqliteService(this.factory, {this.ruta = 'inmoconecta_perfiles.db'});
  final DatabaseFactory factory;
  final String ruta;
  Future<Database>? _apertura;

  Future<Database> get _db async {
    try {
      return await (_apertura ??= factory.openDatabase(
        ruta,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) async {
            await db.execute(
              'CREATE TABLE perfiles (uid TEXT PRIMARY KEY, rol TEXT NOT NULL)',
            );
          },
        ),
      ));
    } catch (_) {
      _apertura = null;
      rethrow;
    }
  }

  @override
  Future<PerfilUsuario?> leer(String uid) async {
    final filas = await (await _db).query(
      'perfiles',
      where: 'uid = ?',
      whereArgs: [uid],
    );
    if (filas.isEmpty) return null;
    final rol = filas.single['rol'];
    if (rol is! String || !PerfilUsuario.roles.contains(rol)) return null;
    return PerfilUsuario(id: uid, rol: rol, soloLectura: true);
  }

  @override
  Future<void> guardar(PerfilUsuario perfil) async {
    await (await _db).insert('perfiles', {
      'uid': perfil.id,
      'rol': perfil.rol,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> borrar(String uid) async {
    await (await _db).delete('perfiles', where: 'uid = ?', whereArgs: [uid]);
  }

  Future<void> cerrar() async {
    if (_apertura != null) await (await _apertura!).close();
    _apertura = null;
  }
}
