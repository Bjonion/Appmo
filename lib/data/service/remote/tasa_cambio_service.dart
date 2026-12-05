import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../domain/models/tasa_cambio.dart';

class TasaCambioService {
  TasaCambioService({
    Future<http.Response> Function(Uri)? solicitar,
    this.espera = const Duration(seconds: 8),
  }) : _solicitar = solicitar ?? http.get;
  final Future<http.Response> Function(Uri) _solicitar;
  final Duration espera;

  Future<TasaCambio> consultar() async {
    final respuesta = await _solicitar(
      Uri.parse('https://open.er-api.com/v6/latest/USD'),
    ).timeout(espera);
    if (respuesta.statusCode != 200) {
      throw StateError('HTTP ${respuesta.statusCode}');
    }
    final json = jsonDecode(respuesta.body);
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Respuesta inválida');
    }
    return TasaCambio.desdeJson(json);
  }
}
