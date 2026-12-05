class AccesoViewModel {
  final List<String> roles = const ['Comprador', 'Propietario', 'Agente'];
  String rolSeleccionado = 'Comprador';
  bool ocultarContrasena = true;
  String? validarCorreo(String? value) {
    final correo = value?.trim() ?? '';
    if (correo.isEmpty) return 'Ingresa tu correo electrónico';
    if (!correo.contains('@') || !correo.contains('.')) {
      return 'Ingresa un correo válido';
    }
    return null;
  }

  String? validarContrasena(String? value) {
    if (value == null || value.isEmpty) return 'Ingresa tu contraseña';
    if (value.length < 6) return 'Usa al menos 6 caracteres';
    return null;
  }
}
