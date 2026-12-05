import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:appflutter/data/service/remote/propiedad_documento.dart';
import 'package:appflutter/domain/models/propiedad.dart';
import 'package:appflutter/domain/models/oportunidad.dart';
import 'package:appflutter/ui/registro_oportunidad/widgets/registro_oportunidad_pantalla.dart';

void main() {
  testWidgets(
    'Edición remota selecciona inmueble por ID y conserva datos al fallar',
    (tester) async {
      tester.view.physicalSize = const Size(900, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const propiedad = Propiedad(
        id: 'p1',
        titulo: 'Casa',
        ciudad: 'Envigado',
        sector: 'Centro',
        tipo: 'Casa',
        precio: r'$ 400.000.000',
        habitaciones: 3,
        banos: 2,
        area: 95,
        descripcion: 'Prueba',
        responsable: 'Prueba',
      );
      final otraInstancia = PropiedadDocumento.leer(
        'p1',
        PropiedadDocumento.convertir(propiedad, 'uid'),
      );
      final oportunidad = Oportunidad(
        id: 'o1',
        propiedad: otraInstancia,
        captador: 'Andrés Gómez',
        colocador: 'Julián López',
        precioVenta: 400000000,
        comisionTotal: 12000000,
        porcentajeCaptador: 50,
        porcentajeColocador: 50,
        estado: 'Registrada',
      );
      final ids = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          home: RegistroOportunidadPantalla(
            propiedades: const [propiedad],
            oportunidad: oportunidad,
            guardar: (o) async {
              ids.add(o.id);
              throw Exception('Sin conexión');
            },
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      for (var i = 0; i < 2; i++) {
        await tester.ensureVisible(find.text('Guardar oportunidad'));
        await tester.tap(find.text('Guardar oportunidad'));
        await tester.pumpAndSettle();
        expect(find.textContaining('No se pudo guardar.'), findsOneWidget);
      }
      expect(ids, ['o1', 'o1']);
      expect(find.text('12000000'), findsOneWidget);
      expect(find.byType(RegistroOportunidadPantalla), findsOneWidget);
    },
  );
}
