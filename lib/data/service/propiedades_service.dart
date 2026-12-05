import 'package:appflutter/domain/models/propiedad.dart';

/// Contrato asíncrono compartido por memoria, nube y futura caché.
abstract class PropiedadesService {
  Future<List<Propiedad>> consultar();
  Future<void> agregar(Propiedad propiedad);
}
