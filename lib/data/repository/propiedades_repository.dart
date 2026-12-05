import 'package:appflutter/domain/models/propiedad.dart';

import '../service/propiedades_service.dart';
import '../service/propiedades_cache_service.dart';

class PropiedadesRepository {
  PropiedadesRepository(this._service);
  final PropiedadesService _service;
  bool get desdeCache => _service is EstadoCatalogoLocal && (_service as EstadoCatalogoLocal).desdeCache;
  String? get avisoLocal => _service is EstadoCatalogoLocal ? (_service as EstadoCatalogoLocal).avisoLocal : null;
  Future<List<Propiedad>> consultar() => _service.consultar();
  Future<void> agregar(Propiedad propiedad) => _service.agregar(propiedad);
}
