import 'package:appflutter/domain/models/propiedad.dart';

class Oportunidad {
  const Oportunidad({
    this.id = '',
    required this.propiedad,
    required this.captador,
    required this.colocador,
    required this.precioVenta,
    required this.comisionTotal,
    required this.porcentajeCaptador,
    required this.porcentajeColocador,
    required this.estado,
  });

  final String id;
  final Propiedad propiedad;
  final String captador;
  final String colocador;
  final int precioVenta;
  final int comisionTotal;
  final double porcentajeCaptador;
  final double porcentajeColocador;
  final String estado;

  double get valorCaptador =>
      (comisionTotal * porcentajeCaptador).round() / 100;

  double get valorColocador =>
      ((comisionTotal * 100) - (comisionTotal * porcentajeCaptador).round()) /
      100;
}
