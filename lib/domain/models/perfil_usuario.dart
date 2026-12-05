class PerfilUsuario {
  const PerfilUsuario({
    required this.id,
    required this.rol,
    this.soloLectura = false,
  });
  final bool soloLectura;
  final String id;
  final String rol;

  static const roles = ['Comprador', 'Propietario', 'Agente'];
}
