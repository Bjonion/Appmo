import 'package:appflutter/domain/models/propiedad.dart';

import '../service/propiedades_service.dart';

class PropiedadesRepository {
  PropiedadesRepository(this._service);
  final PropiedadesService _service;
  List<Propiedad> consultar() => _service.consultar();
  void agregar(Propiedad propiedad) => _service.agregar(propiedad);
}
