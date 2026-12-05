import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:appflutter/data/repository/autenticacion_repository.dart';
import 'package:appflutter/data/repository/perfiles_repository.dart';
import 'package:appflutter/data/service/autenticacion_service.dart';
import 'package:appflutter/data/service/perfiles_service.dart';
import 'package:appflutter/domain/models/usuario_autenticado.dart';
import 'package:appflutter/domain/models/error_autenticacion.dart';
import 'package:appflutter/ui/sesion/view_model/sesion_view_model.dart';
import 'package:appflutter/ui/sesion/widgets/sesion_pantalla.dart';
import 'package:appflutter/ui/catalogo/widgets/catalogo_pantalla.dart';

class AuthPrueba implements AutenticacionService {
  final eventos = StreamController<UsuarioAutenticado?>.broadcast();
  @override
  Stream<UsuarioAutenticado?> get cambiosDeSesion => eventos.stream;
  @override
  Future<UsuarioAutenticado> ingresar(String correo, String clave) async {
    if (clave != 'correcta') {
      throw ErrorAutenticacion.desdeCodigo('invalid-credential');
    }
    final usuario = UsuarioAutenticado(id: 'uid', correo: correo);
    eventos.add(usuario);
    return usuario;
  }

  @override
  Future<UsuarioAutenticado> registrar(String correo, String clave) =>
      ingresar(correo, clave);
  @override
  Future<void> cerrarSesion() async => eventos.add(null);
}

class PerfilesPrueba implements PerfilesService {
  bool fallaCreacion = false;
  int intentos = 0;
  @override
  Future<void> crearCompradorSiFalta(String uid, String correo) async {
    intentos++;
    if (fallaCreacion) throw Exception('sin conexión');
  }

  Future<Map<String, dynamic>?> Function(String) respuesta = (_) async => {
    'rol': 'Agente',
  };
  @override
  Future<Map<String, dynamic>?> consultar(String uid) => respuesta(uid);
}

void main() {
  late AuthPrueba auth;
  late PerfilesPrueba perfiles;
  late SesionViewModel sesion;
  setUp(() {
    auth = AuthPrueba();
    perfiles = PerfilesPrueba();
    sesion = SesionViewModel(
      AutenticacionRepository(auth),
      PerfilesRepository(perfiles),
    );
  });
  tearDown(() async {
    sesion.dispose();
    await auth.eventos.close();
  });

  test('Registro recupera perfil fallido sin crear otra identidad', () async {
    perfiles.fallaCreacion = true;
    perfiles.respuesta = (_) async => perfiles.intentos < 2 ? null : {'rol': 'Comprador'};
    await sesion.registrar('nuevo@example.com', 'correcta');
    await Future<void>.delayed(Duration.zero);
    expect(sesion.usuario?.id, 'uid');
    expect(sesion.perfil, isNull);
    expect(sesion.error, isNotNull);
    perfiles.fallaCreacion = false;
    await sesion.reintentar();
    expect(sesion.perfil?.rol, 'Comprador');
    expect(perfiles.intentos, 2);
  });

  test('Perfil ausente o rol desconocido bloquea acceso', () async {
    for (final datos in [
      null,
      {'rol': 'Administrador'},
      {'rol': 3},
    ]) {
      perfiles.respuesta = (_) async => datos;
      auth.eventos.add(const UsuarioAutenticado(id: 'uid', correo: null));
      await Future<void>.delayed(Duration.zero);
      expect(sesion.perfil, isNull);
      expect(sesion.error, contains('perfil válido'));
    }
  });

  test('Una consulta tardía no restaura la sesión después de salir', () async {
    final pendiente = Completer<Map<String, dynamic>?>();
    perfiles.respuesta = (_) => pendiente.future;
    auth.eventos.add(const UsuarioAutenticado(id: 'uid', correo: null));
    await Future<void>.delayed(Duration.zero);
    await sesion.salir();
    await Future<void>.delayed(Duration.zero);
    pendiente.complete({'rol': 'Agente'});
    await Future<void>.delayed(Duration.zero);
    expect(sesion.usuario, isNull);
    expect(sesion.perfil, isNull);
    expect(sesion.cargando, isFalse);
  });

  testWidgets('Acceso usa el rol persistido y salir elimina el catálogo', (
    tester,
  ) async {
    sesion.dispose();
    await auth.eventos.close();
    auth = AuthPrueba();
    perfiles = PerfilesPrueba();
    sesion = SesionViewModel(
      AutenticacionRepository(auth),
      PerfilesRepository(perfiles),
    );
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home: SesionPantalla(sesion: sesion)));
    auth.eventos.add(null);
    await tester.pumpAndSettle();
    expect(find.byType(DropdownButtonFormField<String>), findsNothing);
    await tester.enterText(find.byType(TextFormField).at(0), 'a@b.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'incorrecta');
    await tester.tap(find.text('Ingresar'));
    await tester.pumpAndSettle();
    expect(find.text('Correo o contraseña incorrectos.'), findsOneWidget);
    expect(find.byType(CatalogoPantalla), findsNothing);
    await tester.enterText(find.byType(TextFormField).at(1), 'correcta');
    await tester.tap(find.text('Ingresar'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<CatalogoPantalla>(find.byType(CatalogoPantalla)).rol,
      'Agente',
    );
    await tester.tap(find.byTooltip('Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(find.byType(CatalogoPantalla), findsNothing);
    expect(find.text('Ingresar'), findsOneWidget);
  });
}
