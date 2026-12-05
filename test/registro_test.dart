import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:appflutter/ui/acceso/widgets/acceso_pantalla.dart';
import 'package:appflutter/domain/models/error_autenticacion.dart';

void main() {
  testWidgets('Registro conserva datos al fallar y evita envío duplicado', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final pendiente = Completer<void>();
    int registros = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: AccesoPantalla(
          ingresar: (_, _) async {},
          registrar: (correo, clave) {
            registros++;
            expect(correo, 'nuevo@example.com');
            expect(clave, 'correcta');
            return pendiente.future;
          },
        ),
      ),
    );
    await tester.tap(find.text('Crear una cuenta'));
    await tester.pump();
    expect(find.byType(DropdownButtonFormField<String>), findsNothing);
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'nuevo@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'correcta');
    await tester.tap(find.text('Crear cuenta'));
    await tester.pump();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(registros, 1);
    pendiente.completeError(const ErrorAutenticacion('No se pudo registrar.'));
    await tester.pumpAndSettle();
    expect(find.text('No se pudo registrar.'), findsOneWidget);
    expect(find.text('nuevo@example.com'), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).at(1))
          .controller!
          .text,
      'correcta',
    );
  });
}
