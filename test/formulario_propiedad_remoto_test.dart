import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:appflutter/ui/formulario_propiedad/widgets/formulario_propiedad_pantalla.dart';

void main() {
  testWidgets('Fallo de guardado conserva campos y reintento usa el mismo ID', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final ids = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: FormularioPropiedadPantalla(
          rol: 'Propietario',
          guardar: (p) async {
            ids.add(p.id);
            throw Exception('Sin conexión');
          },
        ),
      ),
    );
    Future<void> campo(String etiqueta, String valor) async {
      final finder = find.widgetWithText(TextFormField, etiqueta);
      await tester.ensureVisible(finder);
      await tester.enterText(finder, valor);
    }

    await campo('Título', 'Casa de prueba');
    for (final entrada in [(0, 'Casa'), (1, 'Envigado')]) {
      final control = find
          .byType(DropdownButtonFormField<String>)
          .at(entrada.$1);
      await tester.ensureVisible(control);
      await tester.tap(control);
      await tester.pumpAndSettle();
      await tester.tap(find.text(entrada.$2).last);
      await tester.pumpAndSettle();
    }
    await campo('Dirección o sector', 'Centro');
    await campo('Precio', '400000000');
    await campo('Descripción', 'Descripción de prueba');
    await campo('Habitaciones', '3');
    await campo('Baños', '2');
    await campo('Área (m²)', '95');
    await tester.ensureVisible(find.text('Agregar imagen'));
    await tester.tap(find.text('Agregar imagen'));
    await tester.pump();
    for (var i = 0; i < 2; i++) {
      await tester.ensureVisible(find.text('Guardar propiedad'));
      await tester.tap(find.text('Guardar propiedad'));
      await tester.pumpAndSettle();
      expect(find.textContaining('No se pudo guardar.'), findsOneWidget);
      expect(find.byType(FormularioPropiedadPantalla), findsOneWidget);
    }
    expect(ids, hasLength(2));
    expect(ids.first, isNotEmpty);
    expect(ids.first, ids.last);
    expect(find.text('Casa de prueba'), findsOneWidget);
  });
}
