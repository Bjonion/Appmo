import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:appflutter/main.dart';
import 'package:appflutter/domain/models/propiedad.dart';
import 'package:appflutter/ui/acceso/widgets/acceso_pantalla.dart';
import 'package:appflutter/ui/catalogo/widgets/catalogo_pantalla.dart';
import 'package:appflutter/ui/detalle_propiedad/widgets/detalle_propiedad_pantalla.dart';
import 'package:appflutter/ui/formulario_propiedad/widgets/formulario_propiedad_pantalla.dart';
import 'package:appflutter/ui/oportunidades/widgets/oportunidades_pantalla.dart';
import 'package:appflutter/ui/registro_oportunidad/widgets/registro_oportunidad_pantalla.dart';

const propiedad = Propiedad(
  titulo: 'Apartamento moderno en Laureles',
  ciudad: 'Medellín',
  sector: 'Laureles',
  tipo: 'Apartamento',
  precio: r'$ 480.000.000',
  habitaciones: 3,
  banos: 2,
  area: 96,
  descripcion:
      'Apartamento iluminado con balcón, cocina abierta y excelente '
      'ubicación cerca de parques y servicios.',
  responsable: 'Andrés Gómez',
);

void main() {
  final pantallas = <String, Widget>{
    'p01': const AccesoPantalla(),
    'p02': const CatalogoPantalla(rol: 'Agente'),
    'p03': const DetallePropiedadPantalla(propiedad: propiedad),
    'p04': const FormularioPropiedadPantalla(rol: 'Agente'),
    'p05': const OportunidadesPantalla(rol: 'Agente', propiedades: [propiedad]),
    'p06': const RegistroOportunidadPantalla(propiedades: [propiedad]),
  };
  for (final entrada in pantallas.entries) {
    testWidgets('Conserva el diseño de ${entrada.key}', (tester) async {
      tester.view.physicalSize = const Size(800, 1100);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const MainApp());
      final tema = tester.widget<MaterialApp>(find.byType(MaterialApp)).theme;
      await tester.pumpWidget(MaterialApp(theme: tema, home: entrada.value));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/${entrada.key}.png'),
      );
    });
  }
}
