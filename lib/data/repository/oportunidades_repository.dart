import '../service/oportunidades_cache_service.dart';
import 'package:appflutter/domain/models/oportunidad.dart';

import '../service/oportunidades_service.dart';

class OportunidadesRepository {
  OportunidadesRepository(this._service);
  final OportunidadesService _service;
  bool get desdeCache => _service is EstadoOportunidadesLocal && (_service as EstadoOportunidadesLocal).desdeCache;
  String? get avisoLocal => _service is EstadoOportunidadesLocal ? (_service as EstadoOportunidadesLocal).avisoLocal : null;
  Future<List<Oportunidad>> consultar() => _service.consultar();
  Future<void> guardar(Oportunidad resultado, {Oportunidad? anterior}) =>
      _service.guardar(resultado, anterior: anterior);
}
