import 'dart:convert';

import '../service/preferencias_service.dart';

class PreferenciasCatalogoRepository {
  PreferenciasCatalogoRepository(this._service, String uid)
    : _clave = 'inmoconecta.catalogo.v1.$uid';
  final PreferenciasService _service;
  final String _clave;
  static const ciudades = ['Todas', 'Medellín', 'Envigado'];
  static const tipos = ['Todos', 'Apartamento', 'Casa'];

  Future<({String ciudad, String tipo})> leer() async {
    final texto = await _service.leer(_clave);
    try {
      final datos = texto == null ? null : jsonDecode(texto);
      if (datos is! Map) return (ciudad: 'Todas', tipo: 'Todos');
      return (
        ciudad: ciudades.contains(datos['ciudad'])
            ? datos['ciudad'] as String
            : 'Todas',
        tipo: tipos.contains(datos['tipo']) ? datos['tipo'] as String : 'Todos',
      );
    } on FormatException {
      return (ciudad: 'Todas', tipo: 'Todos');
    }
  }

  Future<void> guardar(String ciudad, String tipo) {
    if (!ciudades.contains(ciudad) || !tipos.contains(tipo)) {
      throw ArgumentError('Filtros no admitidos');
    }
    // Un único valor evita restaurar la mitad de una selección.
    return _service.escribir(
      _clave,
      jsonEncode({'ciudad': ciudad, 'tipo': tipo}),
    );
  }
}
