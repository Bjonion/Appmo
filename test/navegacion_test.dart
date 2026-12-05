import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:appflutter/main.dart';
import 'package:appflutter/ui/catalogo/widgets/catalogo_pantalla.dart';
import 'package:appflutter/ui/detalle_propiedad/widgets/detalle_propiedad_pantalla.dart';
import 'package:appflutter/ui/formulario_propiedad/widgets/formulario_propiedad_pantalla.dart';
import 'package:appflutter/ui/oportunidades/widgets/oportunidades_pantalla.dart';
import 'package:appflutter/ui/registro_oportunidad/widgets/registro_oportunidad_pantalla.dart';

void main() {
  for (final rol in ['Comprador', 'Propietario', 'Agente']) {
    testWidgets('Acceso y recorridos del rol $rol', (tester) async {
      tester.view.physicalSize = const Size(800, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const MainApp());
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'demo@ejemplo.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), '123456');
      if (rol != 'Comprador') {
        await tester.tap(find.byType(DropdownButtonFormField<String>));
        await tester.pumpAndSettle();
        await tester.tap(find.text(rol).last);
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Ingresar'));
      await tester.pumpAndSettle();
      expect(find.byType(CatalogoPantalla), findsOneWidget);
      expect(
        find.text('Publicar propiedad'),
        rol == 'Comprador' ? findsNothing : findsOneWidget,
      );
      expect(
        find.text('Oportunidades'),
        rol == 'Agente' ? findsOneWidget : findsNothing,
      );
      await tester.tap(find.text('Casa familiar en Envigado'));
      await tester.pumpAndSettle();
      final detalle = tester.widget<DetallePropiedadPantalla>(
        find.byType(DetallePropiedadPantalla),
      );
      expect(detalle.propiedad.tipo, 'Casa');
      await tester.pageBack();
      await tester.pumpAndSettle();
      if (rol != 'Comprador') {
        await tester.tap(find.text('Publicar propiedad'));
        await tester.pumpAndSettle();
        expect(find.byType(FormularioPropiedadPantalla), findsOneWidget);
        await tester.tap(find.text('Cancelar'));
        await tester.pumpAndSettle();
      }
      if (rol == 'Agente') {
        await tester.tap(find.text('Oportunidades'));
        await tester.pumpAndSettle();
        expect(find.byType(OportunidadesPantalla), findsOneWidget);
        await tester.tap(find.text('Apartamento moderno en Laureles'));
        await tester.pumpAndSettle();
        expect(find.byType(RegistroOportunidadPantalla), findsOneWidget);
        expect(find.text('Resumen de comisión'), findsOneWidget);
        await tester.tap(find.text('Guardar oportunidad'));
        await tester.pumpAndSettle();
        expect(find.text('Oportunidad guardada.'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byTooltip('Cerrar sesión'));
      await tester.pumpAndSettle();
      expect(find.text('Ingresar'), findsOneWidget);
    });
  }
}
