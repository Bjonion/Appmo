import 'dart:async';
import 'dart:io';

import 'package:appflutter/data/repository/perfiles_repository.dart';
import 'package:appflutter/data/repository/autenticacion_repository.dart';
import 'package:appflutter/data/service/perfil_local_service.dart';
import 'package:appflutter/data/service/perfiles_service.dart';
import 'package:appflutter/data/service/local/perfil_sqlite_service.dart';
import 'package:appflutter/data/service/local/catalogo_sqlite_service.dart';
import 'package:appflutter/data/service/propiedades_cache_service.dart';
import 'package:appflutter/domain/models/perfil_usuario.dart';
import 'package:appflutter/domain/models/usuario_autenticado.dart';
import 'package:appflutter/domain/models/error_autenticacion.dart';
import 'package:appflutter/ui/sesion/view_model/sesion_view_model.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'sesion_test.dart' show AuthPrueba;
import 'catalogo_sqlite_test.dart' show Fuente, propiedad;

class Remoto extends PerfilesService {
  Object? fallo;
  Map<String, dynamic>? datos = {'rol': 'Agente'};
  int creaciones = 0;
  @override
  Future<Map<String, dynamic>?> consultar(String uid) async {
    if (fallo != null) throw fallo!;
    return datos;
  }

  @override
  Future<void> crearCompradorSiFalta(String uid, String correo) async {
    creaciones++;
    datos = {'rol': 'Comprador'};
  }
}

class Local implements PerfilLocalService {
  final datos = <String, PerfilUsuario>{};
  bool fallaGuardado = false;
  @override
  Future<PerfilUsuario?> leer(String uid) async => datos[uid];
  @override
  Future<void> guardar(PerfilUsuario perfil) async {
    if (fallaGuardado) throw StateError('disco');
    datos[perfil.id] = perfil;
  }

  @override
  Future<void> borrar(String uid) async {
    datos.remove(uid);
  }
}

void main() {
  sqfliteFfiInit();
  late Remoto remoto;
  late Local local;
  late PerfilesRepository repo;
  setUp(() {
    remoto = Remoto();
    local = Local();
    repo = PerfilesRepository(remoto, local: local);
  });

  test('perfil confirmado se copia, offline es solo lectura y reconexión valida rol', () async {
    expect(
      (await repo.resolver('uno', 'uno@example.com')).soloLectura,
      isFalse,
    );
    expect(remoto.creaciones, 0);
    remoto.fallo = TimeoutException('red');
    final copia = await repo.resolver('uno', 'uno@example.com');
    expect(copia.rol, 'Agente');
    expect(copia.soloLectura, isTrue);
    await expectLater(
      repo.resolver('dos', null),
      throwsA(isA<ErrorAutenticacion>()),
    );
    remoto.fallo = null;
    remoto.datos = {'rol': 'Comprador'};
    final actualizado = await repo.resolver('uno', null);
    expect(actualizado.rol, 'Comprador');
    expect(actualizado.soloLectura, isFalse);
  });

  test('perfil ausente se crea solamente con confirmación remota', () async {
    remoto.datos = null;
    expect((await repo.resolver('uno', 'uno@example.com')).rol, 'Comprador');
    expect(remoto.creaciones, 1);
    remoto.fallo = FirebaseException(plugin: 'firestore', code: 'unavailable');
    await expectLater(
      repo.resolver('dos', 'dos@example.com'),
      throwsA(isA<ErrorAutenticacion>()),
    );
    expect(remoto.creaciones, 1);
  });

  test('permisos rechazados y perfil inválido eliminan la copia', () async {
    for (final code in ['permission-denied', 'unauthenticated']) {
      local.datos['uno'] = const PerfilUsuario(id: 'uno', rol: 'Agente');
      remoto.fallo = FirebaseException(plugin: 'firestore', code: code);
      await expectLater(
        repo.resolver('uno', null),
        throwsA(isA<FirebaseException>()),
      );
      expect(local.datos['uno'], isNull);
    }
    remoto.fallo = null;
    local.datos['uno'] = const PerfilUsuario(id: 'uno', rol: 'Agente');
    remoto.datos = {'rol': 'Administrador'};
    await expectLater(
      repo.resolver('uno', null),
      throwsA(isA<ErrorAutenticacion>()),
    );
    expect(local.datos['uno'], isNull);
  });

  test('copia de otra identidad o inválida nunca da acceso', () async {
    remoto.fallo = TimeoutException('red');
    for (final perfil in [
      const PerfilUsuario(id: 'otro', rol: 'Agente'),
      const PerfilUsuario(id: 'uno', rol: 'Administrador'),
    ]) {
      local.datos['uno'] = perfil;
      await expectLater(
        repo.resolver('uno', null),
        throwsA(isA<ErrorAutenticacion>()),
      );
    }
  });

  test('un fallo de copia no impide la sesión confirmada', () async {
    local.fallaGuardado = true;
    expect((await repo.resolver('uno', null)).soloLectura, isFalse);
    expect(repo.aviso, isNotNull);
  });

  test(
    'restaurar exige identidad de Authentication y salir elimina el acceso',
    () async {
      final auth = AuthPrueba();
      final sesion = SesionViewModel(AutenticacionRepository(auth), repo);
      local.datos['uno'] = const PerfilUsuario(id: 'uno', rol: 'Agente');
      remoto.fallo = TimeoutException('red');
      try {
        auth.eventos.add(null);
        await Future<void>.delayed(Duration.zero);
        expect(sesion.perfil, isNull);
        auth.eventos.add(const UsuarioAutenticado(id: 'uno', correo: null));
        await Future<void>.delayed(Duration.zero);
        expect(sesion.perfil?.soloLectura, isTrue);
        await sesion.salir();
        await Future<void>.delayed(Duration.zero);
        expect(sesion.perfil, isNull);
        expect(sesion.usuario, isNull);
      } finally {
        sesion.dispose();
        await auth.eventos.close();
      }
    },
  );

  test(
    'SQLite conserva perfil por cuenta al reabrir, siempre solo lectura',
    () async {
      final directorio = await Directory.systemTemp.createTemp('perfil-local-');
      final ruta = '${directorio.path}/perfil.db';
      final primero = PerfilSqliteService(databaseFactoryFfi, ruta: ruta);
      final segundo = PerfilSqliteService(databaseFactoryFfi, ruta: ruta);
      try {
        await primero.guardar(const PerfilUsuario(id: 'uno', rol: 'Agente'));
        await primero.cerrar();
        expect((await segundo.leer('uno'))!.soloLectura, isTrue);
        expect(await segundo.leer('dos'), isNull);
        await segundo.borrar('uno');
        expect(await segundo.leer('uno'), isNull);
      } finally {
        await primero.cerrar();
        await segundo.cerrar();
        await directorio.delete(recursive: true);
      }
    },
  );

  test('perfil local no habilita escritura aunque haya red y se actualice catálogo', () async {
    final db = CatalogoSqliteService(
      databaseFactoryFfi,
      ruta: inMemoryDatabasePath,
    );
    final fuente = Fuente()..datos = [propiedad];
    try {
      await db.guardar('uno', [propiedad], DateTime.now());
      final cache = PropiedadesCacheService(
        fuente,
        db,
        'uno',
        soloLectura: true,
      );
      await expectLater(cache.agregar(propiedad), throwsStateError);
      expect((await cache.consultar()).single.id, propiedad.id);
      expect(cache.desdeCache, isTrue);
      await expectLater(cache.agregar(propiedad), throwsStateError);
      expect(fuente.escrituras, 0);
    } finally {
      await db.cerrar();
    }
  });
}
