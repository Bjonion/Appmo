import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:appflutter/domain/models/tasa_cambio.dart';
import 'package:appflutter/data/service/remote/tasa_cambio_service.dart';
import 'package:appflutter/data/repository/tasa_cambio_repository.dart';
import 'package:appflutter/ui/detalle_propiedad/widgets/referencia_dolares.dart';

Map<String, dynamic> datos() => {
  'result': 'success',
  'base_code': 'USD',
  'rates': {'COP': 4000},
  'time_last_update_unix': 1796428951,
};
void main() {
  test('JSON y dirección de conversión COP a USD', () {
    final tasa = TasaCambio.desdeJson(datos());
    expect(tasa.convertirPesos(400000000), 100000);
    for (final invalido in [0, -1, null, '4000']) {
      expect(
        () => TasaCambio.desdeJson({
          ...datos(),
          'rates': {'COP': invalido},
        }),
        throwsFormatException,
      );
    }
    expect(
      () => TasaCambio.desdeJson({...datos(), 'result': 'error'}),
      throwsFormatException,
    );
  });
  test(
    'HTTP fallido, vacío, JSON inválido y tiempo agotado son errores',
    () async {
      for (final respuesta in [
        http.Response('', 429),
        http.Response('', 200),
        http.Response('{}', 200),
      ]) {
        final servicio = TasaCambioService(solicitar: (_) async => respuesta);
        await expectLater(
          servicio.consultar(),
          throwsA(anyOf(isA<Exception>(), isA<StateError>())),
        );
      }
      final lento = TasaCambioService(
        solicitar: (_) => Completer<http.Response>().future,
        espera: const Duration(milliseconds: 1),
      );
      await expectLater(lento.consultar(), throwsA(isA<TimeoutException>()));
    },
  );
  test(
    'comparte consulta y reutiliza tasa sin enviar precios ni identidad',
    () async {
      var llamadas = 0;
      final repo = TasaCambioRepository(
        TasaCambioService(
          solicitar: (uri) async {
            llamadas++;
            expect(uri.toString(), 'https://open.er-api.com/v6/latest/USD');
            return http.Response(jsonEncode(datos()), 200);
          },
        ),
      );
      await Future.wait([repo.consultar(), repo.consultar()]);
      await repo.consultar();
      expect(llamadas, 1);
    },
  );
  testWidgets('muestra carga, fallo y reintento exitoso', (tester) async {
    var llamadas = 0;
    final pendiente = Completer<http.Response>();
    final repo = TasaCambioRepository(
      TasaCambioService(
        solicitar: (_) {
          llamadas++;
          return llamadas == 1
              ? pendiente.future
              : Future.value(http.Response(jsonEncode(datos()), 200));
        },
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReferenciaDolares(precioPesos: 400000000, repository: repo),
        ),
      ),
    );
    expect(find.text('Consultando tasa de cambio…'), findsOneWidget);
    pendiente.complete(http.Response('', 503));
    await tester.pumpAndSettle();
    expect(find.textContaining('Tasa no disponible.'), findsOneWidget);
    await tester.tap(find.text('Reintentar tasa'));
    await tester.pumpAndSettle();
    expect(find.text('≈ USD 100.000'), findsOneWidget);
    expect(find.textContaining('4000.00 COP'), findsOneWidget);
    expect(find.text('Tasas: ExchangeRate-API'), findsOneWidget);
  });
}
