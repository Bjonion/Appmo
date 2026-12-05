import 'package:flutter/foundation.dart';
import 'package:appflutter/domain/models/propiedad.dart';
import 'package:appflutter/data/repository/propiedades_repository.dart';

class CatalogoViewModel extends ChangeNotifier {
  CatalogoViewModel(this._repository) {
    _resultados = _repository.consultar();
  }
  final PropiedadesRepository _repository;
  late List<Propiedad> _resultados;
  String ciudadSeleccionada = 'Todas';
  String tipoSeleccionado = 'Todos';
  List<Propiedad> get propiedades => _repository.consultar();
  List<Propiedad> get resultados => List.unmodifiable(_resultados);
  void aplicarFiltros() {
    _resultados = propiedades
        .where(
          (p) =>
              (ciudadSeleccionada == 'Todas' ||
                  p.ciudad == ciudadSeleccionada) &&
              (tipoSeleccionado == 'Todos' || p.tipo == tipoSeleccionado),
        )
        .toList();
    notifyListeners();
  }

  void agregar(Propiedad propiedad) {
    _repository.agregar(propiedad);
    aplicarFiltros();
  }
}
