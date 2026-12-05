import 'package:appflutter/domain/models/propiedad.dart';

import '../propiedades_service.dart';
import 'datos_demostracion.dart';

class PropiedadesMemoriaService implements PropiedadesService {
  PropiedadesMemoriaService({List<Propiedad>? iniciales})
    : _datos = List.of(iniciales ?? DatosDemostracion.propiedades);
  final List<Propiedad> _datos;
  @override
  List<Propiedad> consultar() => List.unmodifiable(_datos);
  @override
  void agregar(Propiedad propiedad) => _datos.insert(0, propiedad);
}
