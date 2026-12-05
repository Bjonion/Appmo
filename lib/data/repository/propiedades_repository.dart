import 'package:appflutter/domain/models/propiedad.dart';

import '../service/propiedades_service.dart';

class PropiedadesRepository {
  PropiedadesRepository(this._service);
  final PropiedadesService _service;
  Future<List<Propiedad>> consultar() => _service.consultar();
  Future<void> agregar(Propiedad propiedad) => _service.agregar(propiedad);
}
