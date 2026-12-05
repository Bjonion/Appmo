import 'package:appflutter/domain/models/oportunidad.dart';
import 'package:appflutter/domain/models/propiedad.dart';
import 'package:appflutter/domain/reglas/reglas_comision.dart';

class RegistroOportunidadViewModel {
  static const participantes = [
    'Andrés Gómez',
    'Carolina Ruiz',
    'Julián López',
    'Laura Martínez',
  ];

  String formatearPorcentaje(double valor) {
    if (valor == valor.roundToDouble()) {
      return valor.round().toString();
    }
    return valor.toString();
  }

  String? validarObligatorio(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Campo obligatorio';
    }
    return null;
  }

  String? validarMonto(String? valor) {
    final obligatorio = validarObligatorio(valor);
    if (obligatorio != null) {
      return obligatorio;
    }

    final numero = int.tryParse(valor!.trim());
    if (numero == null || numero <= 0) {
      return 'Debe ser mayor que cero';
    }
    return null;
  }

  String? validarPorcentaje(String? valor) {
    final obligatorio = validarObligatorio(valor);
    if (obligatorio != null) {
      return obligatorio;
    }

    final numero = double.tryParse(valor!.trim().replaceAll(',', '.'));
    if (numero == null || !numero.isFinite || numero < 0 || numero > 100) {
      return 'Usa un valor entre 0 y 100';
    }
    if ((numero * 100 - (numero * 100).round()).abs() > 0.000001) {
      return 'Usa como máximo dos decimales';
    }
    return null;
  }

  String? validarDistribucion({
    required int precioVenta,
    required int comisionTotal,
    required double porcentajeCaptador,
    required double porcentajeColocador,
  }) => ReglasComision.validarDistribucion(
    precioVenta: precioVenta,
    comisionTotal: comisionTotal,
    porcentajeCaptador: porcentajeCaptador,
    porcentajeColocador: porcentajeColocador,
  );
  Oportunidad crear({
    String id = '',
    required Propiedad propiedad,
    required String captador,
    required String colocador,
    required int precioVenta,
    required int comisionTotal,
    required double porcentajeCaptador,
    required double porcentajeColocador,
    required String estado,
  }) => Oportunidad(
    id: id,
    propiedad: propiedad,
    captador: captador,
    colocador: colocador,
    precioVenta: precioVenta,
    comisionTotal: comisionTotal,
    porcentajeCaptador: porcentajeCaptador,
    porcentajeColocador: porcentajeColocador,
    estado: estado,
  );
}
