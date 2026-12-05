import 'package:appflutter/domain/models/oportunidad.dart';

abstract class OportunidadesService {
  List<Oportunidad> consultar();
  void guardar(Oportunidad resultado, {Oportunidad? anterior});
}
