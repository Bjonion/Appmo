import 'dart:async';

import 'package:firebase_core/firebase_core.dart';

import '../../domain/models/propiedad.dart';
import 'propiedades_service.dart';
import 'local/catalogo_sqlite_service.dart';

abstract interface class EstadoCatalogoLocal {
  bool get desdeCache;
  String? get avisoLocal;
}

class SinCopiaCatalogo implements Exception {}

class PropiedadesCacheService
    implements PropiedadesService, EstadoCatalogoLocal {
  PropiedadesCacheService(
    this.remoto,
    this.local,
    this.uid, {
    this.espera = const Duration(seconds: 10),
    this.soloLectura = false,
  });
  final PropiedadesService remoto;
  final CatalogoSqliteService local;
  final String uid;
  final Duration espera;
  final bool soloLectura;
  List<Propiedad>? _ultima;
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
  Future<List<Propiedad>> consultar() async {
    avisoLocal = null;
    List<Propiedad> datos;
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
      if (copia == null) throw SinCopiaCatalogo();
      _ultima = copia.propiedades;
      final fecha = copia.fecha.toLocal().toString().split('.').first;
      avisoLocal =
          'Sin conexión. Copia local del $fecha. Puedes consultar y filtrar; publicar requiere conexión.';
      return copia.propiedades;
    }
    desdeCache = false;
    _ultima = datos;
    await _guardarCopia(datos);
    return datos;
  }

  Future<void> _guardarCopia(List<Propiedad> datos) async {
    try {
      await local.guardar(uid, datos, DateTime.now());
    } catch (_) {
      avisoLocal = 'Datos recibidos, pero no se pudo actualizar la copia local para consultar sin conexión.';
    }
  }

  @override
  Future<void> agregar(Propiedad propiedad) async {
    if (soloLectura || desdeCache) {
      throw StateError('Conéctate y actualiza el catálogo antes de publicar.');
    }
    await remoto.agregar(propiedad);
    // Un fallo local después de publicar no debe aparentar un fallo remoto.
    if (_ultima != null) {
      _ultima = [propiedad, ..._ultima!.where((p) => p.id != propiedad.id)];
      await _guardarCopia(_ultima!);
    }
  }
}
