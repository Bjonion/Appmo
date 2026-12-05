import 'package:flutter_test/flutter_test.dart';
import 'package:appflutter/config/dependencias_demo.dart';
import 'package:appflutter/data/repository/propiedades_repository.dart';
import 'package:appflutter/data/service/propiedades_service.dart';
import 'package:appflutter/data/service/local/datos_demostracion.dart';
import 'package:appflutter/domain/models/propiedad.dart';
import 'package:appflutter/ui/acceso/view_model/acceso_view_model.dart';
import 'package:appflutter/ui/catalogo/view_model/catalogo_view_model.dart';
import 'package:appflutter/ui/formulario_propiedad/view_model/formulario_propiedad_view_model.dart';
import 'package:appflutter/ui/registro_oportunidad/view_model/registro_oportunidad_view_model.dart';
import 'package:appflutter/ui/core/formato_moneda.dart';

class FuenteAlternativa implements PropiedadesService {
  final datos = <Propiedad>[DatosDemostracion.propiedades.last];
  @override
  Future<List<Propiedad>> consultar() async => List.unmodifiable(datos);
  @override
  Future<void> agregar(Propiedad propiedad) async => datos.insert(0, propiedad);
}

void main() {
  test('Acceso conserva mensajes, rol y contraseña demostrativos', () {
    final vm = AccesoViewModel();
    expect(vm.rolSeleccionado, 'Comprador');
    expect(vm.ocultarContrasena, isTrue);
    expect(vm.validarCorreo(' '), 'Ingresa tu correo electrónico');
    expect(vm.validarCorreo('correo'), 'Ingresa un correo válido');
    expect(vm.validarCorreo(' demo@ejemplo.com '), isNull);
    expect(vm.validarContrasena(null), 'Ingresa tu contraseña');
    expect(vm.validarContrasena('123'), 'Usa al menos 6 caracteres');
    expect(vm.validarContrasena('123456'), isNull);
  });
  test('Los filtros se aplican solo al confirmar y se combinan', () async {
    final vm = DependenciasDemo.catalogo();
    await vm.cargar();
    addTearDown(vm.dispose);
    vm.ciudadSeleccionada = 'Medellín';
    vm.tipoSeleccionado = 'Casa';
    expect(vm.resultados, hasLength(2));
    vm.aplicarFiltros();
    expect(vm.resultados, isEmpty);
    vm.tipoSeleccionado = 'Apartamento';
    vm.aplicarFiltros();
    expect(vm.resultados.single.titulo, contains('Laureles'));
    vm.ciudadSeleccionada = 'Todas';
    vm.tipoSeleccionado = 'Todos';
    vm.aplicarFiltros();
    expect(vm.resultados, hasLength(2));
  });
  test(
    'Guardar propiedad mantiene filtros, orden y aviso a la vista',
    () async {
      final vm = DependenciasDemo.catalogo();
      await vm.cargar();
      addTearDown(vm.dispose);
      var cambios = 0;
      vm.addListener(() => cambios++);
      vm.ciudadSeleccionada = 'Envigado';
      await vm.agregar(DatosDemostracion.propiedades.first);
      expect(vm.propiedades, hasLength(3));
      expect(vm.propiedades.first, same(DatosDemostracion.propiedades.first));
      expect(vm.resultados.single.ciudad, 'Envigado');
      expect(cambios, 1);
      expect(() => vm.propiedades.clear(), throwsUnsupportedError);
    },
  );
  test(
    'El ciclo de vida de la demo no se transforma en persistencia',
    () async {
      final a = DependenciasDemo.catalogo();
      final b = DependenciasDemo.catalogo();
      await a.cargar();
      await b.cargar();
      addTearDown(a.dispose);
      addTearDown(b.dispose);
      await a.agregar(DatosDemostracion.propiedades.first);
      expect(a.propiedades, hasLength(3));
      expect(b.propiedades, hasLength(2));
    },
  );
  test('El catálogo acepta otra fuente sin cambiar el ViewModel', () async {
    final vm = CatalogoViewModel(PropiedadesRepository(FuenteAlternativa()));
    await vm.cargar();
    addTearDown(vm.dispose);
    expect(vm.propiedades.single.tipo, 'Casa');
    vm.ciudadSeleccionada = 'Medellín';
    vm.aplicarFiltros();
    expect(vm.resultados, isEmpty);
  });
  test('Formulario conserva validaciones y conversión de datos', () {
    final vm = FormularioPropiedadViewModel();
    expect(vm.validarObligatorio(' '), 'Campo obligatorio');
    expect(vm.validarNumeroPositivo('0'), 'Ingresa un valor mayor que cero');
    expect(vm.validarNumeroPositivo('abc'), isNotNull);
    expect(vm.validarNumeroPositivo('3'), isNull);
    final p = vm.crear(
      titulo: ' Casa nueva ',
      ciudad: 'Envigado',
      sector: ' Centro ',
      tipo: 'Casa',
      precio: '400000000',
      habitaciones: '3',
      banos: '2',
      area: '95',
      descripcion: ' Descripción ',
      responsable: ' Julián ',
    );
    expect(p.titulo, 'Casa nueva');
    expect(p.precio, r'$ 400.000.000');
    expect(p.area, 95);
    expect(p.responsable, 'Julián');
  });
  test('Comisión conserva límites, mensajes y decimales', () {
    final vm = RegistroOportunidadViewModel();
    expect(vm.validarMonto('0'), 'Debe ser mayor que cero');
    expect(vm.validarPorcentaje('-1'), isNotNull);
    expect(vm.validarPorcentaje('101'), isNotNull);
    expect(vm.validarPorcentaje('49,5'), isNull);
    expect(
      vm.validarDistribucion(
        precioVenta: 100,
        comisionTotal: 101,
        porcentajeCaptador: 50,
        porcentajeColocador: 50,
      ),
      'La comisión no puede superar el precio de venta.',
    );
    expect(
      vm.validarDistribucion(
        precioVenta: 100,
        comisionTotal: 3,
        porcentajeCaptador: 50,
        porcentajeColocador: 40,
      ),
      'Los porcentajes deben sumar exactamente 100 %.',
    );
    expect(
      vm.validarDistribucion(
        precioVenta: 100,
        comisionTotal: 5,
        porcentajeCaptador: 49.5,
        porcentajeColocador: 50.5,
      ),
      isNull,
    );
  });
  test(
    'Crear y actualizar oportunidad conserva conteo, estado y reparto',
    () async {
      final lista = DependenciasDemo.oportunidades(
        DatosDemostracion.propiedades,
      );
      addTearDown(lista.dispose);
      await lista.cargar();
      final vm = RegistroOportunidadViewModel();
      final anterior = lista.oportunidades.last;
      final nueva = vm.crear(
        propiedad: anterior.propiedad,
        captador: anterior.captador,
        colocador: anterior.colocador,
        precioVenta: 400000000,
        comisionTotal: 12000000,
        porcentajeCaptador: 60,
        porcentajeColocador: 40,
        estado: anterior.estado,
      );
      await lista.guardar(nueva, anterior: anterior);
      expect(lista.oportunidades, hasLength(2));
      expect(lista.oportunidades.last.estado, 'Reservada');
      expect(nueva.valorCaptador, 7200000);
      expect(nueva.valorColocador, 4800000);
      expect(formatearPesos(nueva.valorCaptador), r'$ 7.200.000');
      await lista.guardar(nueva);
      expect(lista.oportunidades, hasLength(3));
      expect(lista.oportunidades.first, same(nueva));
    },
  );
}
