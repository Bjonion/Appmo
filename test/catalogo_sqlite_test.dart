import 'dart:async';

import 'package:appflutter/data/service/local/catalogo_sqlite_service.dart';
import 'package:appflutter/data/service/propiedades_cache_service.dart';
import 'package:appflutter/data/service/propiedades_service.dart';
import 'package:appflutter/domain/models/propiedad.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class Fuente extends PropiedadesService {
  Object? fallo;
  int escrituras = 0;
  List<Propiedad> datos = [];
  @override
  Future<List<Propiedad>> consultar() async {
    if (fallo != null) throw fallo!;
    return datos;
  }

  @override
  Future<void> agregar(Propiedad propiedad) async {
    escrituras++;
  }
}

const propiedad = Propiedad(
  id: 'uno',
  titulo: 'Casa',
  ciudad: 'Envigado',
  sector: 'Centro',
  tipo: 'Casa',
  precio: '\$ 400.000.000',
  habitaciones: 3,
  banos: 2,
  area: 80,
  descripcion: 'Amplia',
  responsable: 'Agente',
);

void main() {
  sqfliteFfiInit();
  late CatalogoSqliteService local;
  late Fuente fuente;
  late PropiedadesCacheService service;
  setUp(() {
    local = CatalogoSqliteService(
      databaseFactoryFfi,
      ruta: inMemoryDatabasePath,
    );
    fuente = Fuente()..datos = [propiedad];
    service = PropiedadesCacheService(fuente, local, 'andres');
  });
  tearDown(() => local.cerrar());

  test(
    'SQLite restaura campos y separa cuentas, incluso una copia vacía',
    () async {
      final fecha = DateTime.utc(2026, 12, 5);
      await local.guardar('andres', [propiedad], fecha);
      await local.guardar('julian', [], fecha);
      expect(
        (await local.leer('andres'))!.propiedades.single.precio,
        propiedad.precio,
      );
      expect((await local.leer('andres'))!.fecha, fecha);
      expect((await local.leer('julian'))!.propiedades, isEmpty);
      expect(await local.leer('otra'), isNull);
    },
  );

  test('fallo de red usa SQLite, bloquea escritura y se recupera', () async {
    await service.consultar();
    fuente.fallo = TimeoutException('sin red');
    expect((await service.consultar()).single.id, 'uno');
    expect(service.desdeCache, isTrue);
    await expectLater(service.agregar(propiedad), throwsStateError);
    expect(fuente.escrituras, 0);
    fuente.fallo = null;
    fuente.datos = [];
    expect(await service.consultar(), isEmpty);
    expect(service.desdeCache, isFalse);
    expect(service.avisoLocal, isNull);
    expect((await local.leer('andres'))!.propiedades, isEmpty);
  });

  test('sin copia no aparenta catálogo vacío', () async {
    fuente.fallo = FirebaseException(plugin: 'firestore', code: 'unavailable');
    await expectLater(service.consultar(), throwsA(isA<SinCopiaCatalogo>()));
  });

  test('rechazo de permisos no usa copia y la invalida', () async {
    await service.consultar();
    fuente.fallo = FirebaseException(
      plugin: 'firestore',
      code: 'permission-denied',
    );
    await expectLater(service.consultar(), throwsA(isA<FirebaseException>()));
    expect(await local.leer('andres'), isNull);
  });

  test('publicación confirmada actualiza copia sin duplicar', () async {
    await service.consultar();
    await service.agregar(propiedad);
    expect((await local.leer('andres'))!.propiedades.length, 1);
    expect(fuente.escrituras, 1);
  });
}
