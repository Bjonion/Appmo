import 'package:appflutter/domain/models/oportunidad.dart';

abstract class OportunidadesService {
  Future<List<Oportunidad>> consultar();
  Future<void> guardar(Oportunidad resultado, {Oportunidad? anterior});
}
