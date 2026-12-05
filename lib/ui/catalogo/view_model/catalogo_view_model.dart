import 'package:flutter/foundation.dart';

import '../../../domain/models/propiedad.dart';
import '../../../data/repository/propiedades_repository.dart';

class CatalogoViewModel extends ChangeNotifier {
  CatalogoViewModel(this._repository);
  final PropiedadesRepository _repository;
  List<Propiedad> _propiedades = [];
  List<Propiedad> _resultados = [];
  bool cargando = false;
  String? error;
  bool _cerrado = false;
  String ciudadSeleccionada = 'Todas';
  String tipoSeleccionado = 'Todos';
  List<Propiedad> get propiedades => List.unmodifiable(_propiedades);
  List<Propiedad> get resultados => List.unmodifiable(_resultados);

  Future<void> cargar() async {
    if (cargando || _cerrado) return;
    cargando = true;
    error = null;
    notifyListeners();
    try {
      final datos = await _repository.consultar();
      if (_cerrado) return;
      _propiedades = datos;
      _filtrar();
    } catch (_) {
      if (_cerrado) return;
      error = 'No se pudo cargar el catálogo. Revisa tu conexión y reintenta.';
    } finally {
      if (!_cerrado) {
        cargando = false;
        notifyListeners();
      }
    }
  }

  void _filtrar() {
    _resultados = _propiedades
        .where(
          (p) =>
              (ciudadSeleccionada == 'Todas' ||
                  p.ciudad == ciudadSeleccionada) &&
              (tipoSeleccionado == 'Todos' || p.tipo == tipoSeleccionado),
        )
        .toList();
  }

  void aplicarFiltros() {
    _filtrar();
    notifyListeners();
  }

  Future<void> agregar(Propiedad propiedad) async {
    await _repository.agregar(propiedad);
    if (_cerrado) return;
    _propiedades = [
      propiedad,
      ..._propiedades.where(
        (p) => propiedad.id.isEmpty || p.id != propiedad.id,
      ),
    ];
    aplicarFiltros();
  }

  @override
  void dispose() {
    _cerrado = true;
    super.dispose();
  }
}
