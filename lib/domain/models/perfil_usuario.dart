class PerfilUsuario {
  const PerfilUsuario({required this.id, required this.rol});
  final String id;
  final String rol;

  static const roles = ['Comprador', 'Propietario', 'Agente'];
}
