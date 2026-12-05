import 'package:flutter_test/flutter_test.dart';
import 'package:appflutter/data/service/remote/oportunidad_documento.dart';
import 'package:appflutter/domain/models/oportunidad.dart';
import 'package:appflutter/domain/models/propiedad.dart';
import 'package:appflutter/data/service/oportunidades_service.dart';
import 'package:appflutter/data/repository/oportunidades_repository.dart';
import 'package:appflutter/ui/oportunidades/view_model/oportunidades_view_model.dart';
import 'package:appflutter/ui/registro_oportunidad/view_model/registro_oportunidad_view_model.dart';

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
Oportunidad ejemplo({double captador = 49.5, double colocador = 50.5}) =>
    Oportunidad(
      id: 'o1',
      propiedad: propiedad,
      captador: 'A',
      colocador: 'B',
      precioVenta: 400000000,
      comisionTotal: 12000001,
      porcentajeCaptador: captador,
      porcentajeColocador: colocador,
      estado: 'Registrada',
    );

class FuentePrueba implements OportunidadesService {
  bool fallar = false;
  @override
  Future<List<Oportunidad>> consultar() async {
    if (fallar) throw Exception('sin red');
    return [];
  }

  @override
  Future<void> guardar(Oportunidad o, {Oportunidad? anterior}) async {
    if (fallar) throw Exception('sin red');
  }
}

void main() {
  test('Porcentajes exactos y montos redondeados conservan la comisión', () {
    final original = ejemplo();
    final datos = OportunidadDocumento.convertir(original, 'uid');
    expect(datos['captadorBp'], 4950);
    expect(datos['colocadorBp'], 5050);
    final copia = OportunidadDocumento.leer('o1', datos, propiedad);
    expect(copia.porcentajeCaptador, 49.5);
    expect(
      (copia.valorCaptador * 100).round() +
          (copia.valorColocador * 100).round(),
      copia.comisionTotal * 100,
    );
    expect(
      () => OportunidadDocumento.convertir(ejemplo(captador: 20), 'uid'),
      throwsFormatException,
    );
  });
  test('Porcentaje rechaza NaN, infinitos y precisión no admitida', () {
    final vm = RegistroOportunidadViewModel();
    for (final valor in ['NaN', 'Infinity', '50.001', '-1', '101']) {
      expect(vm.validarPorcentaje(valor), isNotNull);
    }
    expect(vm.validarPorcentaje('49,50'), isNull);
  });
  test(
    'Error recuperable, guardado fallido no fabrica una oportunidad',
    () async {
      final fuente = FuentePrueba()..fallar = true;
      final vm = OportunidadesViewModel(OportunidadesRepository(fuente));
      addTearDown(vm.dispose);
      await vm.cargar();
      expect(vm.error, isNotNull);
      await expectLater(vm.guardar(ejemplo()), throwsException);
      expect(vm.oportunidades, isEmpty);
      fuente.fallar = false;
      await vm.cargar();
      expect(vm.error, isNull);
      await vm.guardar(ejemplo());
      final anterior = vm.oportunidades.single;
      await vm.guardar(
        ejemplo(captador: 50, colocador: 50),
        anterior: anterior,
      );
      expect(vm.oportunidades, hasLength(1));
      expect(vm.oportunidades.single.porcentajeCaptador, 50);
    },
  );
}
