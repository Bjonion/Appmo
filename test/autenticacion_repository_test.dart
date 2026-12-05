import 'dart:async';

import 'package:appflutter/data/repository/autenticacion_repository.dart';
import 'package:appflutter/data/service/autenticacion_service.dart';
import 'package:appflutter/domain/models/error_autenticacion.dart';
import 'package:appflutter/domain/models/usuario_autenticado.dart';
import 'package:flutter_test/flutter_test.dart';

class _ServicioPrueba implements AutenticacionService {
  final eventos = StreamController<UsuarioAutenticado?>.broadcast();
  String? correoRecibido;
  String? claveRecibida;
  int llamadas = 0;
  ErrorAutenticacion? fallo;

  @override
  Stream<UsuarioAutenticado?> get cambiosDeSesion => eventos.stream;

  @override
  Future<UsuarioAutenticado> ingresar(String correo, String contrasena) async {
    llamadas++;
    correoRecibido = correo;
    claveRecibida = contrasena;
    if (fallo != null) throw fallo!;
    final usuario = UsuarioAutenticado(id: 'usuario-prueba', correo: correo);
    eventos.add(usuario);
    return usuario;
  }

  @override
  Future<UsuarioAutenticado> registrar(String correo, String contrasena) =>
      ingresar(correo, contrasena);

  @override
  Future<void> cerrarSesion() async => eventos.add(null);
}

void main() {
  late _ServicioPrueba servicio;
  late AutenticacionRepository repositorio;

  setUp(() {
    servicio = _ServicioPrueba();
    repositorio = AutenticacionRepository(servicio);
  });
  tearDown(() => servicio.eventos.close());

  test('Normaliza correo y conserva exactamente la contraseña', () async {
    await repositorio.ingresar(' usuario@ejemplo.com ', ' clave con espacios ');
    expect(servicio.correoRecibido, 'usuario@ejemplo.com');
    expect(servicio.claveRecibida, ' clave con espacios ');
  });

  test('Entradas inválidas no llegan al servicio', () async {
    for (final correo in ['', 'sin-arroba', 'a @b.com']) {
      await expectLater(
        repositorio.ingresar(correo, 'abcdef'),
        throwsA(isA<ErrorAutenticacion>()),
      );
    }
    await expectLater(
      repositorio.ingresar('a@b.com', ''),
      throwsA(isA<ErrorAutenticacion>()),
    );
    await expectLater(
      repositorio.registrar('a@b.com', '123'),
      throwsA(isA<ErrorAutenticacion>()),
    );
    expect(servicio.llamadas, 0);
  });

  test('Publica identidad al registrar y sesión vacía al salir', () async {
    final esperado = expectLater(
      repositorio.cambiosDeSesion,
      emitsInOrder([
        isA<UsuarioAutenticado>().having((u) => u.id, 'id', 'usuario-prueba'),
        isNull,
      ]),
    );
    await repositorio.registrar('a@b.com', 'abcdef');
    await repositorio.cerrarSesion();
    await esperado;
  });

  test('Propaga un fallo sin fabricar un usuario autenticado', () async {
    servicio.fallo = ErrorAutenticacion.desdeCodigo('network-request-failed');
    await expectLater(
      repositorio.ingresar('a@b.com', 'abcdef'),
      throwsA(same(servicio.fallo)),
    );
  });

  test('Errores de ingreso no revelan si una cuenta existe', () {
    final mensaje = ErrorAutenticacion.desdeCodigo('invalid-credential')
        .mensaje;
    for (final codigo in ['wrong-password', 'user-not-found']) {
      expect(ErrorAutenticacion.desdeCodigo(codigo).mensaje, mensaje);
    }
    expect(
      ErrorAutenticacion.desdeCodigo('error-interno-con-datos').mensaje,
      isNot(contains('error-interno-con-datos')),
    );
  });
}
