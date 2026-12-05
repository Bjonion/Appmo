import '../../../data/service/oportunidades_cache_service.dart';
import 'package:flutter/foundation.dart';
import 'package:appflutter/domain/models/oportunidad.dart';
import 'package:appflutter/data/repository/oportunidades_repository.dart';

class OportunidadesViewModel extends ChangeNotifier {
  OportunidadesViewModel(this._repository);
  final OportunidadesRepository _repository;
  List<Oportunidad> _datos = [];
  List<Oportunidad> get oportunidades => List.unmodifiable(_datos);
  bool get desdeCache => _repository.desdeCache;
  String? get avisoLocal => _repository.avisoLocal;
  bool get puedeEscribir => !cargando && error == null && !desdeCache;
  bool cargando = false;
  String? error;
  bool _cerrado = false;
  Future<void> cargar() async {
    if (cargando || _cerrado) return;
    cargando = true;
    error = null;
    notifyListeners();
    try {
      final datos = await _repository.consultar();
      if (!_cerrado) _datos = datos;
    } catch (fallo) {
      if (!_cerrado) {
        _datos = [];
        error = fallo is SinCopiaOportunidades ? 'Sin conexión y sin copia local de oportunidades. Conéctate para cargarlas.' : 'No se pudieron cargar las oportunidades. Revisa tu conexión y reintenta.';
      }
    } finally {
      if (!_cerrado) {
        cargando = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _cerrado = true;
    super.dispose();
  }

  Future<void> guardar(Oportunidad resultado, {Oportunidad? anterior}) async {
    await _repository.guardar(resultado, anterior: anterior);
    if (_cerrado) return;
    if (anterior == null) {
      _datos = [
        resultado,
        ..._datos.where((o) => resultado.id.isEmpty || o.id != resultado.id),
      ];
    } else {
      _datos = _datos
          .map(
            (o) =>
                identical(o, anterior) ||
                    (anterior.id.isNotEmpty && o.id == anterior.id)
                ? resultado
                : o,
          )
          .toList();
    }
    notifyListeners();
  }
}
