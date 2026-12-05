import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repository/autenticacion_repository.dart';
import '../../../data/repository/perfiles_repository.dart';
import '../../../domain/models/usuario_autenticado.dart';
import '../../../domain/models/perfil_usuario.dart';
import '../../../domain/models/error_autenticacion.dart';

class SesionViewModel extends ChangeNotifier {
  SesionViewModel(this.auth, this.perfiles) {
    _suscripcion = auth.cambiosDeSesion.listen(
      _resolver,
      onError: (_) {
        _revision++;
        perfil = null;
        cargando = false;
        error = 'No se pudo comprobar la sesión. Intenta salir e ingresar de nuevo.';
        notifyListeners();
      },
    );
  }
  final AutenticacionRepository auth;
  final PerfilesRepository perfiles;
  late final StreamSubscription<UsuarioAutenticado?> _suscripcion;
  UsuarioAutenticado? usuario;
  PerfilUsuario? perfil;
  bool cargando = true;
  String? error;
  int _revision = 0;
  bool _cerrado = false;

  Future<void> _resolver(UsuarioAutenticado? nuevo) async {
    final revision = ++_revision;
    usuario = nuevo;
    perfil = null;
    error = null;
    cargando = nuevo != null;
    notifyListeners();
    if (nuevo == null) return;
    try {
      if (nuevo.correo != null) {
        await perfiles.crearCompradorSiFalta(nuevo.id, nuevo.correo!);
        if (_cerrado || revision != _revision) return;
      }
      final resultado = await perfiles.consultar(nuevo.id);
      if (_cerrado || revision != _revision) return;
      perfil = resultado;
    } catch (e) {
      if (_cerrado || revision != _revision) return;
      error = e is ErrorAutenticacion ? e.mensaje : 'No se pudo consultar tu perfil. Revisa tu conexión e intenta de nuevo.';
    }
    if (_cerrado || revision != _revision) return;
    cargando = false;
    notifyListeners();
  }

  Future<void> reintentar() => _resolver(usuario);
  Future<void> ingresar(String correo, String clave) async {
    await auth.ingresar(correo, clave);
  }

  Future<void> salir() => auth.cerrarSesion();

  Future<void> registrar(String correo, String clave) async {
    await auth.registrar(correo, clave);
    // El evento de Authentication resuelve el perfil. Si la creación falla,
    // Reintentar o un nuevo ingreso recuperan el perfil sin duplicar la cuenta.
  }

  @override
  void dispose() {
    _cerrado = true;
    _revision++;
    _suscripcion.cancel();
    super.dispose();
  }
}
