/// Identidad verificada. El rol se resolverá con el perfil persistido;
/// nunca con el selector demostrativo de la pantalla de acceso.
class UsuarioAutenticado {
  const UsuarioAutenticado({required this.id, required this.correo});

  final String id;
  final String? correo;
}
