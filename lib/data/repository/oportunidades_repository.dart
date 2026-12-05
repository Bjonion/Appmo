import 'package:appflutter/domain/models/oportunidad.dart';

import '../service/oportunidades_service.dart';

class OportunidadesRepository {
  OportunidadesRepository(this._service);
  final OportunidadesService _service;
  List<Oportunidad> consultar() => _service.consultar();
  void guardar(Oportunidad resultado, {Oportunidad? anterior}) =>
      _service.guardar(resultado, anterior: anterior);
}
