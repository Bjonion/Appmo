import 'package:cloud_firestore/cloud_firestore.dart';

import '../perfiles_service.dart';

class FirestorePerfilesService implements PerfilesService {
  FirestorePerfilesService(this._db);
  final FirebaseFirestore _db;

  @override
  Future<void> crearCompradorSiFalta(String uid, String correo) async {
    final referencia = _db.collection('usuarios').doc(uid);
    await _db.runTransaction((transaccion) async {
      final actual = await transaccion.get(referencia);
      if (!actual.exists) {
        transaccion.set(referencia, {
          'id': uid,
          'correo': correo,
          'rol': 'Comprador',
          'fechaCreacion': FieldValue.serverTimestamp(),
        });
      }
    });
  }

  @override
  Future<Map<String, dynamic>?> consultar(String uid) async {
    final documento = await _db
        .collection('usuarios')
        .doc(uid)
        .get(const GetOptions(source: Source.server));
    return documento.data();
  }
}
