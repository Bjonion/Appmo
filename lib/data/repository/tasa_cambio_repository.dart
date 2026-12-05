import '../../domain/models/tasa_cambio.dart';
import '../service/remote/tasa_cambio_service.dart';

class TasaCambioRepository {
  TasaCambioRepository(this.service);
  final TasaCambioService service;
  static final compartida = TasaCambioRepository(TasaCambioService());
  TasaCambio? _copia;
  DateTime? _consultada;
  Future<TasaCambio>? _pendiente;

  Future<TasaCambio> consultar() async {
    if (_copia != null &&
        DateTime.now().difference(_consultada!) < const Duration(hours: 24)) {
      return _copia!;
    }
    // Comparte la petición entre detalles y evita consultas repetidas al proveedor.
    if (_pendiente != null) return _pendiente!;
    final peticion = service.consultar();
    _pendiente = peticion;
    try {
      final tasa = await peticion;
      _copia = tasa;
      _consultada = DateTime.now();
      return tasa;
    } finally {
      _pendiente = null;
    }
  }
}
