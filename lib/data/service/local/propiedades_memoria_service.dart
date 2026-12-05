import 'package:appflutter/domain/models/propiedad.dart';

import '../propiedades_service.dart';
import 'datos_demostracion.dart';

class PropiedadesMemoriaService implements PropiedadesService {
  PropiedadesMemoriaService({List<Propiedad>? iniciales})
    : _datos = List.of(iniciales ?? DatosDemostracion.propiedades);
  final List<Propiedad> _datos;
  @override
  Future<List<Propiedad>> consultar() async => List.unmodifiable(_datos);
  @override
  Future<void> agregar(Propiedad propiedad) async =>
      _datos.insert(0, propiedad);
}
