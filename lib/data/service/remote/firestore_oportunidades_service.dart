import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../domain/models/oportunidad.dart';
import '../oportunidades_service.dart';
import 'propiedad_documento.dart';
import 'oportunidad_documento.dart';

class FirestoreOportunidadesService implements OportunidadesService {
  FirestoreOportunidadesService(this._db, this._uid);
  final FirebaseFirestore _db;
  final String _uid;

  @override
  Future<List<Oportunidad>> consultar() async {
    final docs = await _db
        .collection('oportunidades')
        .where('creadoPor', isEqualTo: _uid)
        .get(const GetOptions(source: Source.server));
    final resultados = <Oportunidad>[];
    for (final doc in docs.docs) {
      final datos = doc.data();
      final inmueble = await _db
          .collection('propiedades')
          .doc(datos['propiedadId'] as String)
          .get(const GetOptions(source: Source.server));
      if (!inmueble.exists) {
        throw const FormatException('Propiedad no disponible');
      }
      resultados.add(
        OportunidadDocumento.leer(
          doc.id,
          datos,
          PropiedadDocumento.leer(inmueble.id, inmueble.data()!),
        ),
      );
    }
    return resultados;
  }

  @override
  Future<void> guardar(Oportunidad resultado, {Oportunidad? anterior}) async {
    if (resultado.id.isEmpty) throw ArgumentError('Falta ID de oportunidad');
    final referencia = _db.collection('oportunidades').doc(resultado.id);
    final datos = OportunidadDocumento.convertir(resultado, _uid);
    await _db.runTransaction((tx) async {
      final actual = await tx.get(referencia);
      if (actual.exists && actual.data()!['creadoPor'] != _uid) {
        throw StateError('Oportunidad ajena');
      }
      if (actual.exists && anterior == null) {
        if (datos.keys.every((k) => actual.data()![k] == datos[k])) return;
        throw StateError('ID existente con datos distintos');
      }
      if (!actual.exists && anterior != null) {
        throw StateError('Oportunidad eliminada');
      }
      tx.set(referencia, datos);
    });
  }
}
