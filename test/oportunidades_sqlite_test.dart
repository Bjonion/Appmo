import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:appflutter/data/repository/oportunidades_repository.dart';
import 'package:appflutter/ui/oportunidades/widgets/oportunidades_pantalla.dart';

import 'package:appflutter/data/service/local/oportunidades_sqlite_service.dart';
import 'package:appflutter/data/service/oportunidades_cache_service.dart';
import 'package:appflutter/data/service/oportunidades_service.dart';
import 'package:appflutter/domain/models/propiedad.dart';
import 'package:appflutter/domain/models/oportunidad.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class Fuente extends OportunidadesService {
  Object? fallo;
  int escrituras = 0;
  List<Oportunidad> datos = [];
  @override
  Future<List<Oportunidad>> consultar() async {
    if (fallo != null) throw fallo!;
    return datos;
  }

  @override
  Future<void> guardar(Oportunidad oportunidad, {Oportunidad? anterior}) async {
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

const oportunidad = Oportunidad(
  id: 'op-uno',
  propiedad: propiedad,
  captador: 'Andrés',
  colocador: 'Julián',
  precioVenta: 400000000,
  comisionTotal: 12000000,
  porcentajeCaptador: 60,
  porcentajeColocador: 40,
  estado: 'Registrada',
);

void main() {
  sqfliteFfiInit();
  late OportunidadesSqliteService local;
  late Fuente fuente;
  late OportunidadesCacheService service;
  setUp(() {
    local = OportunidadesSqliteService(
      databaseFactoryFfi,
      ruta: inMemoryDatabasePath,
    );
    fuente = Fuente()..datos = [oportunidad];
    service = OportunidadesCacheService(fuente, local, 'andres');
  });
  tearDown(() => local.cerrar());

  test(
    'SQLite restaura campos y separa cuentas, incluso una copia vacía',
    () async {
      final fecha = DateTime.utc(2026, 12, 5);
      await local.guardar('andres', [oportunidad], fecha);
      await local.guardar('julian', [], fecha);
      expect(
        (await local.leer('andres'))!.oportunidades.single.porcentajeCaptador,
        60,
      );
      expect((await local.leer('andres'))!.fecha, fecha);
      expect((await local.leer('julian'))!.oportunidades, isEmpty);
      expect(await local.leer('otra'), isNull);
    },
  );

  test('fallo de red usa SQLite, bloquea escritura y se recupera', () async {
    await service.consultar();
    fuente.fallo = TimeoutException('sin red');
    expect((await service.consultar()).single.id, 'op-uno');
    expect(service.desdeCache, isTrue);
    await expectLater(service.guardar(oportunidad), throwsStateError);
    expect(fuente.escrituras, 0);
    fuente.fallo = null;
    fuente.datos = [];
    expect(await service.consultar(), isEmpty);
    expect(service.desdeCache, isFalse);
    expect(service.avisoLocal, isNull);
    expect((await local.leer('andres'))!.oportunidades, isEmpty);
  });

  test('sin copia no aparenta catálogo vacío', () async {
    fuente.fallo = FirebaseException(plugin: 'firestore', code: 'unavailable');
    await expectLater(
      service.consultar(),
      throwsA(isA<SinCopiaOportunidades>()),
    );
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

  test('la copia permanece al cerrar y volver a abrir SQLite', () async {
    final carpeta = await Directory.systemTemp.createTemp(
      'inmoconecta-sqlite-',
    );
    final ruta = '${carpeta.path}/prueba.db';
    final primera = OportunidadesSqliteService(databaseFactoryFfi, ruta: ruta);
    final segunda = OportunidadesSqliteService(databaseFactoryFfi, ruta: ruta);
    try {
      await primera.guardar('agente', [oportunidad], DateTime.now());
      await primera.cerrar();
      final copia = await segunda.leer('agente');
      expect(copia!.oportunidades.single.propiedad.titulo, 'Casa');
      expect(copia.oportunidades.single.valorCaptador, 7200000);
      expect(copia.oportunidades.single.valorColocador, 4800000);
      expect(await segunda.leer('otro-agente'), isNull);
    } finally {
      await primera.cerrar();
      await segunda.cerrar();
      await carpeta.delete(recursive: true);
    }
  });

  testWidgets('copia local permite consulta pero bloquea crear y editar', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await service.consultar();
    });
    fuente.fallo = TimeoutException('sin red');
    await tester.pumpWidget(
      MaterialApp(
        home: OportunidadesPantalla(
          rol: 'Agente',
          propiedades: const [propiedad],
          repository: OportunidadesRepository(service),
        ),
      ),
    );
    await tester.runAsync(() async {
      // Espera a la lectura real de SQLite fuera del reloj simulado.
      for (var i = 0; i < 100 && service.avisoLocal == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    await tester.pumpAndSettle();
    expect(find.textContaining('Sin conexión. Copia local'), findsOneWidget);
    final boton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Nueva oportunidad'),
    );
    expect(boton.onPressed, isNull);
    await tester.tap(find.text('Casa'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Solo consulta · copia local'), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
    expect(fuente.escrituras, 0);
    await tester.pumpWidget(const SizedBox());
  });

  test('publicación confirmada actualiza copia sin duplicar', () async {
    await service.consultar();
    await service.guardar(oportunidad);
    expect((await local.leer('andres'))!.oportunidades.length, 1);
    expect(fuente.escrituras, 1);
  });
}
