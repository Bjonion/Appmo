import 'package:firebase_auth/firebase_auth.dart';

import '../../../domain/models/error_autenticacion.dart';
import '../../../domain/models/usuario_autenticado.dart';
import '../autenticacion_service.dart';

class FirebaseAutenticacionService implements AutenticacionService {
  FirebaseAutenticacionService(this._auth);

  final FirebaseAuth _auth;

  UsuarioAutenticado _convertir(User usuario) =>
      UsuarioAutenticado(id: usuario.uid, correo: usuario.email);

  @override
  Stream<UsuarioAutenticado?> get cambiosDeSesion => _auth
      .authStateChanges()
      .map((usuario) => usuario == null ? null : _convertir(usuario));

  Future<UsuarioAutenticado> _autenticar(
    Future<UserCredential> Function() operacion,
  ) async {
    try {
      final credencial = await operacion();
      final usuario = credencial.user;
      if (usuario == null) {
        throw const ErrorAutenticacion('No se pudo confirmar la sesión.');
      }
      return _convertir(usuario);
    } on FirebaseAuthException catch (error) {
      throw ErrorAutenticacion.desdeCodigo(error.code);
    }
  }

  @override
  Future<UsuarioAutenticado> ingresar(String correo, String contrasena) =>
      _autenticar(
        () => _auth.signInWithEmailAndPassword(
          email: correo,
          password: contrasena,
        ),
      );

  @override
  Future<UsuarioAutenticado> registrar(String correo, String contrasena) =>
      _autenticar(
        () => _auth.createUserWithEmailAndPassword(
          email: correo,
          password: contrasena,
        ),
      );

  @override
  Future<void> cerrarSesion() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (error) {
      throw ErrorAutenticacion.desdeCodigo(error.code);
    }
  }
}
