import '../../../data/service/propiedades_cache_service.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/models/propiedad.dart';
import '../../../data/repository/propiedades_repository.dart';
import '../../../data/repository/preferencias_catalogo_repository.dart';

class CatalogoViewModel extends ChangeNotifier {
  CatalogoViewModel(this._repository, {this.preferencias});
  final PreferenciasCatalogoRepository? preferencias;
  bool _preferenciasLeidas = false;
  bool guardandoFiltros = false;
  String? avisoPreferencias;
  final PropiedadesRepository _repository;
  List<Propiedad> _propiedades = [];
  List<Propiedad> _resultados = [];
  bool get desdeCache => _repository.desdeCache;
  String? get avisoLocal => _repository.avisoLocal;
  bool get puedeEscribir => !cargando && error == null && !desdeCache;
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
      if (!_preferenciasLeidas) {
        _preferenciasLeidas = true;
        try {
          final filtros = await preferencias?.leer();
          if (_cerrado) return;
          if (filtros != null) {
            ciudadSeleccionada = filtros.ciudad;
            tipoSeleccionado = filtros.tipo;
          }
        } catch (_) {
          avisoPreferencias = 'No se pudieron recuperar tus filtros. Puedes elegirlos de nuevo.';
        }
      }
      final datos = await _repository.consultar();
      if (_cerrado) return;
      _propiedades = datos;
      _filtrar();
    } catch (fallo) {
      if (_cerrado) return;
      _propiedades = [];
      _resultados = [];
      error = fallo is SinCopiaCatalogo ? 'Sin conexión y sin copia local. Conéctate para cargar el catálogo.' : 'No se pudo cargar el catálogo. Revisa tu conexión y reintenta.';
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

  Future<void> aplicarFiltros() async {
    if (guardandoFiltros || _cerrado) return;
    _filtrar();
    avisoPreferencias = null;
    guardandoFiltros = preferencias != null;
    notifyListeners();
    if (preferencias == null) return;
    try {
      await preferencias!.guardar(ciudadSeleccionada, tipoSeleccionado);
    } catch (_) {
      if (!_cerrado) avisoPreferencias = 'Los filtros se aplicaron, pero no se pudieron recordar. Pulsa Filtrar para reintentar.';
    } finally {
      if (!_cerrado) {
        guardandoFiltros = false;
        notifyListeners();
      }
    }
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
    _filtrar();
    notifyListeners();
  }

  @override
  void dispose() {
    _cerrado = true;
    super.dispose();
  }
}
