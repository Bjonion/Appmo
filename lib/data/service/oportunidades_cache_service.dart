import 'dart:async';

import 'package:firebase_core/firebase_core.dart';

import '../../domain/models/oportunidad.dart';
import 'oportunidades_service.dart';
import 'local/oportunidades_sqlite_service.dart';

abstract interface class EstadoOportunidadesLocal {
  bool get desdeCache;
  String? get avisoLocal;
}

class SinCopiaOportunidades implements Exception {}

class OportunidadesCacheService
    implements OportunidadesService, EstadoOportunidadesLocal {
  OportunidadesCacheService(
    this.remoto,
    this.local,
    this.uid, {
    this.espera = const Duration(seconds: 10),
    this.soloLectura = false,
  });
  final OportunidadesService remoto;
  final OportunidadesSqliteService local;
  final String uid;
  final Duration espera;
  final bool soloLectura;
  List<Oportunidad>? _ultima;
  @override
  bool desdeCache = false;
  @override
  String? avisoLocal;

  bool _errorRed(Object error) =>
      error is TimeoutException ||
      error is FirebaseException &&
          const [
            'unavailable',
            'deadline-exceeded',
            'network-request-failed',
          ].contains(error.code);

  @override
  Future<List<Oportunidad>> consultar() async {
    avisoLocal = null;
    List<Oportunidad> datos;
    try {
      if (soloLectura) throw TimeoutException('Perfil pendiente de verificación');
      datos = await remoto.consultar().timeout(espera);
    } catch (error) {
      if (!_errorRed(error)) {
        _ultima = null;
        if (error is FirebaseException &&
            const [
              'permission-denied',
              'unauthenticated',
            ].contains(error.code)) {
          try {
            await local.borrar(uid);
          } catch (_) {
            /* No ocultar el error remoto. */
          }
        }
        rethrow;
      }
      desdeCache = true;
      final copia = await local.leer(uid);
      if (copia == null) throw SinCopiaOportunidades();
      _ultima = copia.oportunidades;
      final fecha = copia.fecha.toLocal().toString().split('.').first;
      avisoLocal =
          'Sin conexión. Copia local del $fecha. Puedes consultar comisiones; crear y editar requiere conexión.';
      return copia.oportunidades;
    }
    desdeCache = false;
    _ultima = datos;
    await _guardarCopia(datos);
    return datos;
  }

  Future<void> _guardarCopia(List<Oportunidad> datos) async {
    try {
      await local.guardar(uid, datos, DateTime.now());
    } catch (_) {
      avisoLocal = 'Datos recibidos, pero no se pudo actualizar la copia local para consultar sin conexión.';
    }
  }

  @override
  Future<void> guardar(Oportunidad propiedad, {Oportunidad? anterior}) async {
    if (soloLectura || desdeCache) {
      throw StateError(
        'Conéctate y actualiza las oportunidades antes de guardar.',
      );
    }
    await remoto.guardar(propiedad, anterior: anterior);
    // Un fallo local después de publicar no debe aparentar un fallo remoto.
    if (_ultima != null) {
      _ultima = [propiedad, ..._ultima!.where((p) => p.id != propiedad.id)];
      await _guardarCopia(_ultima!);
    }
  }
}
