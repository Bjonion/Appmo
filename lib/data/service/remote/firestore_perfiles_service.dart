import 'package:cloud_firestore/cloud_firestore.dart';

import '../perfiles_service.dart';

class FirestorePerfilesService implements PerfilesService {
  FirestorePerfilesService(this._db);
  final FirebaseFirestore _db;

  @override
  Future<Map<String, dynamic>?> consultar(String uid) async {
    final documento = await _db
        .collection('usuarios')
        .doc(uid)
        .get(const GetOptions(source: Source.server));
    return documento.data();
  }
}
