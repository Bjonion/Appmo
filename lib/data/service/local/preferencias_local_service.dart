import 'package:shared_preferences/shared_preferences.dart';

import '../preferencias_service.dart';

/// Solo ajustes no sensibles. Nunca contraseñas, tokens ni permisos.
class PreferenciasLocalService implements PreferenciasService {
  final _preferencias = SharedPreferencesAsync();
  @override
  Future<String?> leer(String clave) => _preferencias.getString(clave);
  @override
  Future<void> escribir(String clave, String valor) =>
      _preferencias.setString(clave, valor);
}
