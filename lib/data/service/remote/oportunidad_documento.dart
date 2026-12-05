import '../../../domain/models/oportunidad.dart';
import '../../../domain/models/propiedad.dart';

class OportunidadDocumento {
  static int puntos(double porcentaje) {
    if (!porcentaje.isFinite ||
        porcentaje < 0 ||
        porcentaje > 100 ||
        (porcentaje * 100 - (porcentaje * 100).round()).abs() > 0.000001) {
      throw const FormatException('Porcentaje inválido');
    }
    return (porcentaje * 100).round();
  }

  static Map<String, dynamic> convertir(Oportunidad o, String uid) {
    final captador = puntos(o.porcentajeCaptador);
    final colocador = puntos(o.porcentajeColocador);
    if (captador + colocador != 10000 ||
        o.propiedad.id.isEmpty ||
        o.precioVenta <= 0 ||
        o.comisionTotal <= 0 ||
        o.comisionTotal > o.precioVenta) {
      throw const FormatException('Oportunidad inválida');
    }
    return {
      'propiedadId': o.propiedad.id,
      'captador': o.captador,
      'colocador': o.colocador,
      'precioVenta': o.precioVenta,
      'comisionTotal': o.comisionTotal,
      'captadorBp': captador,
      'colocadorBp': colocador,
      'estado': o.estado,
      'creadoPor': uid,
    };
  }

  static Oportunidad leer(
    String id,
    Map<String, dynamic> datos,
    Propiedad propiedad,
  ) {
    final o = Oportunidad(
      id: id,
      propiedad: propiedad,
      captador: datos['captador'] as String,
      colocador: datos['colocador'] as String,
      precioVenta: datos['precioVenta'] as int,
      comisionTotal: datos['comisionTotal'] as int,
      porcentajeCaptador: (datos['captadorBp'] as int) / 100,
      porcentajeColocador: (datos['colocadorBp'] as int) / 100,
      estado: datos['estado'] as String,
    );
    convertir(o, datos['creadoPor'] as String);
    return o;
  }
}
