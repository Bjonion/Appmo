import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../domain/models/propiedad.dart';
import '../propiedades_service.dart';
import 'propiedad_documento.dart';

class FirestorePropiedadesService implements PropiedadesService {
  FirestorePropiedadesService(this._db, this._uid);
  final FirebaseFirestore _db;
  final String _uid;

  @override
  Future<List<Propiedad>> consultar() async {
    final resultado = await _db
        .collection('propiedades')
        .get(const GetOptions(source: Source.server));
    return resultado.docs
        .map((d) => PropiedadDocumento.leer(d.id, d.data()))
        .toList();
  }

  @override
  Future<void> agregar(Propiedad propiedad) async {
    if (propiedad.id.isEmpty) {
      throw ArgumentError('La propiedad necesita un ID.');
    }
    final documento = _db.collection('propiedades').doc(propiedad.id);
    final datos = PropiedadDocumento.convertir(propiedad, _uid);
    // Una transacción falla sin conexión; no encola una publicación silenciosa.
    // El mismo ID se reutiliza al reintentar para no duplicar una publicación.
    await _db.runTransaction((tx) async {
      final existente = await tx.get(documento);
      if (existente.exists) {
        final anteriores = existente.data()!;
        if (!datos.keys.every((k) => anteriores[k] == datos[k])) {
          throw StateError(
            'El identificador ya corresponde a otra publicación.',
          );
        }
        return;
      }
      tx.set(documento, datos);
    });
  }
}
