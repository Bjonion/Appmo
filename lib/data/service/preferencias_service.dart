abstract class PreferenciasService {
  Future<String?> leer(String clave);
  Future<void> escribir(String clave, String valor);
}
