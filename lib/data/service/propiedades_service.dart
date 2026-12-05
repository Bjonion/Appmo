import 'package:appflutter/domain/models/propiedad.dart';

/// Contrato síncrono de la etapa demostrativa; se adaptará al integrar I/O.
abstract class PropiedadesService {
  List<Propiedad> consultar();
  void agregar(Propiedad propiedad);
}
