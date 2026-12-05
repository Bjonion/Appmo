import 'dart:convert';

import 'package:sqflite_common/sqlite_api.dart';

import '../../../domain/models/propiedad.dart';
import '../remote/propiedad_documento.dart';

class CopiaCatalogo {
  CopiaCatalogo(this.propiedades, this.fecha);
  final List<Propiedad> propiedades;
  final DateTime fecha;
}

/// Una instantánea por cuenta; nunca almacena credenciales.
class CatalogoSqliteService {
  CatalogoSqliteService(this.factory, {this.ruta = 'inmoconecta.db'});
  final DatabaseFactory factory;
  final String ruta;
  Future<Database>? _apertura;
  Future<Database> get _db async {
    try {
      return await (_apertura ??= factory.openDatabase(
        ruta,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, version) async {
            await db.execute(
              'CREATE TABLE catalogo (uid TEXT PRIMARY KEY, datos TEXT NOT NULL, fecha TEXT NOT NULL)',
            );
          },
        ),
      ));
    } catch (_) {
      _apertura = null;
      rethrow;
    }
  }

  Future<CopiaCatalogo?> leer(String uid) async {
    final filas = await (await _db).query(
      'catalogo',
      where: 'uid = ?',
      whereArgs: [uid],
    );
    if (filas.isEmpty) return null;
    final fila = filas.single;
    final datos = jsonDecode(fila['datos'] as String) as List;
    return CopiaCatalogo(
      datos.map((e) {
        final mapa = Map<String, dynamic>.from(e as Map);
        return PropiedadDocumento.leer(mapa['id'] as String, mapa);
      }).toList(),
      DateTime.parse(fila['fecha'] as String),
    );
  }

  Future<void> guardar(
    String uid,
    List<Propiedad> datos,
    DateTime fecha,
  ) async {
    await (await _db).insert('catalogo', {
      'uid': uid,
      'datos': jsonEncode(
        datos
            .map((p) => {'id': p.id, ...PropiedadDocumento.convertir(p, uid)})
            .toList(),
      ),
      'fecha': fecha.toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> borrar(String uid) async {
    await (await _db).delete('catalogo', where: 'uid = ?', whereArgs: [uid]);
  }

  Future<void> cerrar() async {
    if (_apertura != null) await (await _apertura!).close();
    _apertura = null;
  }
}
