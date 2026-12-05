import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:appflutter/data/service/preferencias_service.dart';
import 'package:appflutter/data/service/local/propiedades_memoria_service.dart';
import 'package:appflutter/data/repository/preferencias_catalogo_repository.dart';
import 'package:appflutter/data/repository/propiedades_repository.dart';
import 'package:appflutter/ui/catalogo/view_model/catalogo_view_model.dart';
import 'package:appflutter/ui/catalogo/widgets/catalogo_pantalla.dart';

class AlmacenPrueba implements PreferenciasService {
  final datos = <String, String>{};
  bool fallaEscritura = false;
  @override
  Future<String?> leer(String clave) async => datos[clave];
  @override
  Future<void> escribir(String clave, String valor) async {
    if (fallaEscritura) throw Exception('Almacenamiento no disponible');
    datos[clave] = valor;
  }
}

void main() {
  test('Restaura preferencias por cuenta sin mezclar usuarios', () async {
    final almacen = AlmacenPrueba();
    final a = PreferenciasCatalogoRepository(almacen, 'a');
    final b = PreferenciasCatalogoRepository(almacen, 'b');
    await a.guardar('Envigado', 'Casa');
    expect(await b.leer(), (ciudad: 'Todas', tipo: 'Todos'));
    await b.guardar('Medellín', 'Apartamento');
    expect(await PreferenciasCatalogoRepository(almacen, 'a').leer(), (
      ciudad: 'Envigado',
      tipo: 'Casa',
    ));
    expect(await b.leer(), (ciudad: 'Medellín', tipo: 'Apartamento'));
  });
  test(
    'Datos corruptos o valores retirados restauran opciones válidas',
    () async {
      final almacen = AlmacenPrueba();
      final repo = PreferenciasCatalogoRepository(almacen, 'a');
      await repo.guardar('Envigado', 'Casa');
      final clave = almacen.datos.keys.single;
      for (final valor in ['no-json', '[]', '{"ciudad":123,"tipo":"Local"}']) {
        almacen.datos[clave] = valor;
        expect(await repo.leer(), (ciudad: 'Todas', tipo: 'Todos'));
      }
    },
  );
  test(
    'Aplicar guarda; fallo local no impide filtrar y permite reintentar',
    () async {
      final almacen = AlmacenPrueba()..fallaEscritura = true;
      final vm = CatalogoViewModel(
        PropiedadesRepository(PropiedadesMemoriaService()),
        preferencias: PreferenciasCatalogoRepository(almacen, 'a'),
      );
      addTearDown(vm.dispose);
      await vm.cargar();
      vm.ciudadSeleccionada = 'Envigado';
      vm.tipoSeleccionado = 'Casa';
      await vm.aplicarFiltros();
      expect(vm.resultados.single.ciudad, 'Envigado');
      expect(vm.avisoPreferencias, isNotNull);
      expect(vm.guardandoFiltros, isFalse);
      almacen.fallaEscritura = false;
      await vm.aplicarFiltros();
      expect(vm.avisoPreferencias, isNull);
      final siguiente = CatalogoViewModel(
        PropiedadesRepository(PropiedadesMemoriaService()),
        preferencias: PreferenciasCatalogoRepository(almacen, 'a'),
      );
      addTearDown(siguiente.dispose);
      await siguiente.cargar();
      expect(siguiente.ciudadSeleccionada, 'Envigado');
      expect(siguiente.tipoSeleccionado, 'Casa');
      expect(siguiente.resultados.single.tipo, 'Casa');
    },
  );
  testWidgets('Selectores y resultados reflejan los filtros restaurados', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final almacen = AlmacenPrueba();
    final repo = PreferenciasCatalogoRepository(almacen, 'a');
    await repo.guardar('Envigado', 'Casa');
    await tester.pumpWidget(
      MaterialApp(
        home: CatalogoPantalla(
          rol: 'Comprador',
          repository: PropiedadesRepository(PropiedadesMemoriaService()),
          preferencias: repo,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ciudad-Envigado')), findsOneWidget);
    expect(find.byKey(const ValueKey('tipo-Casa')), findsOneWidget);
    expect(find.text('Casa familiar en Envigado'), findsOneWidget);
    expect(find.text('Apartamento moderno en Laureles'), findsNothing);
  });
}
