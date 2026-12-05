/// Reglas del prototipo vigente. El 3 % de la presentación no es un límite aquí.
class ReglasComision {
  static String? validarDistribucion({
    required int precioVenta,
    required int comisionTotal,
    required double porcentajeCaptador,
    required double porcentajeColocador,
  }) {
    if (comisionTotal > precioVenta) {
      return 'La comisión no puede superar el precio de venta.';
    }
    if (((porcentajeCaptador + porcentajeColocador) - 100).abs() > 0.001) {
      return 'Los porcentajes deben sumar exactamente 100 %.';
    }
    return null;
  }
}
