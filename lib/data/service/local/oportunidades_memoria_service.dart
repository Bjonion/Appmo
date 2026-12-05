import 'package:appflutter/domain/models/oportunidad.dart';
import 'package:appflutter/domain/models/propiedad.dart';

import '../oportunidades_service.dart';
import 'datos_demostracion.dart';

class OportunidadesMemoriaService implements OportunidadesService {
  OportunidadesMemoriaService(List<Propiedad> propiedades)
    : _datos = DatosDemostracion.oportunidades(propiedades);
  final List<Oportunidad> _datos;
  @override
  Future<List<Oportunidad>> consultar() async => List.unmodifiable(_datos);
  @override
  Future<void> guardar(Oportunidad resultado, {Oportunidad? anterior}) async {
    if (anterior == null) {
      _datos.insert(0, resultado);
    } else {
      _datos[_datos.indexOf(anterior)] = resultado;
    }
  }
}
