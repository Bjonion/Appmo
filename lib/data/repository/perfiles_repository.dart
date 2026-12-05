import 'dart:async';

import 'package:firebase_core/firebase_core.dart';

import '../../domain/models/perfil_usuario.dart';
import '../../domain/models/error_autenticacion.dart';
import '../service/perfiles_service.dart';
import '../service/perfil_local_service.dart';

class PerfilesRepository {
  PerfilesRepository(
    this._service, {
    this.local,
    this.espera = const Duration(seconds: 10),
  });
  final PerfilesService _service;
  final PerfilLocalService? local;
  final Duration espera;
  String? aviso;

  Future<void> crearCompradorSiFalta(String uid, String correo) =>
      _service.crearCompradorSiFalta(uid, correo);

  PerfilUsuario _validar(String uid, Map<String, dynamic>? datos) {
    final rol = datos?['rol'];
    if (datos == null || rol is! String || !PerfilUsuario.roles.contains(rol)) {
      throw const ErrorAutenticacion(
        'Tu cuenta no tiene un perfil válido. Contacta al equipo.',
      );
    }
    return PerfilUsuario(id: uid, rol: rol);
  }

  Future<PerfilUsuario> consultar(String uid) async =>
      _validar(uid, await _service.consultar(uid).timeout(espera));

  /// Solo se llama tras recibir una identidad del SDK de Authentication.
  Future<PerfilUsuario> resolver(String uid, String? correo) async {
    aviso = null;
    try {
      var datos = await _service.consultar(uid).timeout(espera);
      if (datos == null && correo != null) {
        // Recupera un registro incompleto; no ejecuta una escritura en cada ingreso.
        await crearCompradorSiFalta(uid, correo);
        datos = await _service.consultar(uid).timeout(espera);
      }
      final perfil = _validar(uid, datos);
      try {
        await local?.guardar(perfil);
      } catch (_) {
        aviso = 'No se pudo guardar el perfil para consultar sin conexión.';
      }
      return perfil;
    } catch (error) {
      final red =
          error is TimeoutException ||
          error is FirebaseException &&
              const [
                'unavailable',
                'deadline-exceeded',
                'network-request-failed',
              ].contains(error.code);
      if (red) {
        PerfilUsuario? copia;
        try {
          copia = await local?.leer(uid);
        } catch (_) {
          /* Se informará que no hay copia válida. */
        }
        if (copia != null &&
            copia.id == uid &&
            PerfilUsuario.roles.contains(copia.rol)) {
          return PerfilUsuario(id: uid, rol: copia.rol, soloLectura: true);
        }
        throw const ErrorAutenticacion(
          'Sin conexión y sin perfil local válido. Conéctate para comprobar tu cuenta.',
        );
      }
      // Nunca recuperar un perfil inválido o cuyo acceso fue rechazado.
      try {
        await local?.borrar(uid);
      } catch (_) {
        /* Mantener el error original. */
      }
      rethrow;
    }
  }
}
