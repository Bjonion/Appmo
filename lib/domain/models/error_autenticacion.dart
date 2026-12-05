class ErrorAutenticacion implements Exception {
  const ErrorAutenticacion(this.mensaje);

  final String mensaje;

  /// Mensajes seguros: no exponen respuestas internas ni confirman si existe
  /// una cuenta al fallar el ingreso.
  factory ErrorAutenticacion.desdeCodigo(String codigo) {
    final mensaje = switch (codigo) {
      'invalid-email' => 'Ingresa un correo válido.',
      'weak-password' => 'Usa una contraseña más segura.',
      'email-already-in-use' => 'No fue posible registrar la cuenta. Intenta ingresar o recuperar el acceso.',
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' => 'Correo o contraseña incorrectos.',
      'user-disabled' => 'Esta cuenta no tiene acceso habilitado.',
      'network-request-failed' =>
        'No fue posible conectar. Revisa tu conexión e intenta de nuevo.',
      'too-many-requests' => 'Demasiados intentos. Espera e intenta de nuevo.',
      'operation-not-allowed' =>
        'El acceso por correo aún no está habilitado. Contacta al equipo.',
      _ => 'No fue posible completar la operación. Intenta de nuevo.',
    };
    return ErrorAutenticacion(mensaje);
  }

  @override
  String toString() => mensaje;
}
