class TasaCambio {
  const TasaCambio({required this.pesosPorDolar, required this.fecha});
  final double pesosPorDolar;
  final DateTime fecha;

  double convertirPesos(num pesos) => pesos / pesosPorDolar;

  factory TasaCambio.desdeJson(Map<String, dynamic> json) {
    final tasas = json['rates'];
    final cop = tasas is Map ? tasas['COP'] : null;
    final fecha = json['time_last_update_unix'];
    if (json['result'] != 'success' ||
        json['base_code'] != 'USD' ||
        cop is! num ||
        !cop.isFinite ||
        cop <= 0 ||
        fecha is! int ||
        fecha <= 0) {
      throw const FormatException('Tasa de cambio no disponible');
    }
    return TasaCambio(
      pesosPorDolar: cop.toDouble(),
      fecha: DateTime.fromMillisecondsSinceEpoch(fecha * 1000, isUtc: true),
    );
  }
}
