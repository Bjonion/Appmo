import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:appflutter/data/service/remote/propiedad_documento.dart';
import 'package:appflutter/data/service/local/datos_demostracion.dart';
import 'package:appflutter/data/service/propiedades_service.dart';
import 'package:appflutter/data/repository/propiedades_repository.dart';
import 'package:appflutter/domain/models/propiedad.dart';
import 'package:appflutter/ui/catalogo/view_model/catalogo_view_model.dart';

class FuenteControlada implements PropiedadesService {
  Future<List<Propiedad>> Function() leer = () async => [];
  bool fallaGuardado = false;
  @override
  Future<List<Propiedad>> consultar() => leer();
  @override
  Future<void> agregar(Propiedad propiedad) async {
    if (fallaGuardado) throw Exception('sin conexión');
  }
}

void main() {
  test('Serialización usa pesos numéricos y mantiene la ficha', () {
    final original = DatosDemostracion.propiedades.first;
    final datos = PropiedadDocumento.convertir(original, 'uid');
    expect(datos['precioPesos'], 480000000);
    expect(datos['creadoPor'], 'uid');
    final resultado = PropiedadDocumento.leer('id', datos);
    expect(resultado.id, 'id');
    expect(resultado.precio, original.precio);
    expect(resultado.titulo, original.titulo);
    expect(
      () =>
          PropiedadDocumento.leer('id', {...datos, 'precioPesos': '480000000'}),
      throwsFormatException,
    );
  });
  test('Distingue carga, vacío y error; permite reintentar', () async {
    final fuente = FuenteControlada();
    final vm = CatalogoViewModel(PropiedadesRepository(fuente));
    addTearDown(vm.dispose);
    final pendiente = Completer<List<Propiedad>>();
    fuente.leer = () => pendiente.future;
    final carga = vm.cargar();
    expect(vm.cargando, isTrue);
    pendiente.completeError(Exception('sin conexión'));
    await carga;
    expect(vm.cargando, isFalse);
    expect(vm.error, isNotNull);
    fuente.leer = () async => [];
    await vm.cargar();
    expect(vm.error, isNull);
    expect(vm.resultados, isEmpty);
  });
  test('No agrega datos si el servidor rechaza el guardado', () async {
    final fuente = FuenteControlada()..fallaGuardado = true;
    final vm = CatalogoViewModel(PropiedadesRepository(fuente));
    addTearDown(vm.dispose);
    await vm.cargar();
    await expectLater(
      vm.agregar(DatosDemostracion.propiedades.first),
      throwsException,
    );
    expect(vm.propiedades, isEmpty);
  });
  test('Una respuesta tardía no notifica un ViewModel eliminado', () async {
    final fuente = FuenteControlada();
    final pendiente = Completer<List<Propiedad>>();
    fuente.leer = () => pendiente.future;
    final vm = CatalogoViewModel(PropiedadesRepository(fuente));
    final carga = vm.cargar();
    vm.dispose();
    pendiente.complete(DatosDemostracion.propiedades);
    await carga;
  });
}
