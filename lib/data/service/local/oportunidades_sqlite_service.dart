import 'dart:convert';

import 'package:sqflite_common/sqlite_api.dart';

import '../../../domain/models/oportunidad.dart';
import '../remote/oportunidad_documento.dart';
import '../remote/propiedad_documento.dart';

class CopiaOportunidades {
  CopiaOportunidades(this.oportunidades, this.fecha);
  final List<Oportunidad> oportunidades;
  final DateTime fecha;
}

/// Una instantánea por cuenta; nunca almacena credenciales.
class OportunidadesSqliteService {
  OportunidadesSqliteService(
    this.factory, {
    this.ruta = 'inmoconecta_oportunidades.db',
  });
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
              'CREATE TABLE oportunidades (uid TEXT PRIMARY KEY, datos TEXT NOT NULL, fecha TEXT NOT NULL)',
            );
          },
        ),
      ));
    } catch (_) {
      _apertura = null;
      rethrow;
    }
  }

  Future<CopiaOportunidades?> leer(String uid) async {
    final filas = await (await _db).query(
      'oportunidades',
      where: 'uid = ?',
      whereArgs: [uid],
    );
    if (filas.isEmpty) return null;
    final fila = filas.single;
    final datos = jsonDecode(fila['datos'] as String) as List;
    return CopiaOportunidades(
      datos.map((e) {
        final mapa = Map<String, dynamic>.from(e as Map);
        return OportunidadDocumento.leer(
          mapa['id'] as String,
          mapa,
          PropiedadDocumento.leer(
            mapa['propiedadId'] as String,
            Map<String, dynamic>.from(mapa['inmueble'] as Map),
          ),
        );
      }).toList(),
      DateTime.parse(fila['fecha'] as String),
    );
  }

  Future<void> guardar(
    String uid,
    List<Oportunidad> datos,
    DateTime fecha,
  ) async {
    await (await _db).insert('oportunidades', {
      'uid': uid,
      'datos': jsonEncode(
        datos
            .map(
              (p) => {
                'id': p.id,
                ...OportunidadDocumento.convertir(p, uid),
                'inmueble': PropiedadDocumento.convertir(p.propiedad, uid),
              },
            )
            .toList(),
      ),
      'fecha': fecha.toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> borrar(String uid) async {
    await (await _db).delete(
      'oportunidades',
      where: 'uid = ?',
      whereArgs: [uid],
    );
  }

  Future<void> cerrar() async {
    if (_apertura != null) await (await _apertura!).close();
    _apertura = null;
  }
}
