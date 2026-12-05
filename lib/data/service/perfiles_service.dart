abstract class PerfilesService {
  Future<Map<String, dynamic>?> consultar(String uid);
  Future<void> crearCompradorSiFalta(String uid, String correo);
}
