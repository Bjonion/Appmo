import '../../../data/repository/tasa_cambio_repository.dart';
import '../../../data/repository/preferencias_catalogo_repository.dart';
import '../../../data/repository/oportunidades_repository.dart';
import '../../../data/repository/propiedades_repository.dart';

import 'package:appflutter/config/dependencias_demo.dart';

import '../view_model/catalogo_view_model.dart';

import 'package:flutter/material.dart';
import 'package:appflutter/domain/models/propiedad.dart';
import 'package:appflutter/ui/detalle_propiedad/widgets/detalle_propiedad_pantalla.dart';
import 'package:appflutter/ui/formulario_propiedad/widgets/formulario_propiedad_pantalla.dart';
import 'package:appflutter/ui/oportunidades/widgets/oportunidades_pantalla.dart';

class CatalogoPantalla extends StatefulWidget {
  const CatalogoPantalla({
    super.key,
    required this.rol,
    this.cerrarSesion,
    this.repository,
    this.preferencias,
    this.oportunidadesRepository,
  });

  final PropiedadesRepository? repository;
  final PreferenciasCatalogoRepository? preferencias;
  final OportunidadesRepository? oportunidadesRepository;

  final Future<void> Function()? cerrarSesion;

  final String rol;

  @override
  State<CatalogoPantalla> createState() => _CatalogoPantallaState();
}

class _CatalogoPantallaState extends State<CatalogoPantalla> {
  late final CatalogoViewModel _viewModel;
  List<Propiedad> get _propiedades => _viewModel.propiedades;
  List<Propiedad> get _resultados => _viewModel.resultados;
  String get _ciudadSeleccionada => _viewModel.ciudadSeleccionada;
  set _ciudadSeleccionada(String valor) =>
      _viewModel.ciudadSeleccionada = valor;
  String get _tipoSeleccionado => _viewModel.tipoSeleccionado;
  set _tipoSeleccionado(String valor) => _viewModel.tipoSeleccionado = valor;

  @override
  void initState() {
    super.initState();
    _viewModel = widget.repository == null
        ? DependenciasDemo.catalogo()
        : CatalogoViewModel(
            widget.repository!,
            preferencias: widget.preferencias,
          );
    _viewModel.addListener(_actualizar);
    _viewModel.cargar();
  }

  void _actualizar() => setState(() {});
  @override
  void dispose() {
    _viewModel.removeListener(_actualizar);
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _aplicarFiltros() => _viewModel.aplicarFiltros();

  Future<void> _abrirFormularioPropiedad() async {
    final nuevaPropiedad = await Navigator.push<Propiedad>(
      context,
      MaterialPageRoute<Propiedad>(
        builder: (context) => FormularioPropiedadPantalla(
          rol: widget.rol,
          guardar: _viewModel.agregar,
        ),
      ),
    );

    if (!mounted || nuevaPropiedad == null) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Propiedad guardada correctamente.')),
    );
  }

  void _abrirOportunidades() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => OportunidadesPantalla(
          rol: widget.rol,
          repository: widget.oportunidadesRepository,
          propiedades: List<Propiedad>.unmodifiable(_propiedades),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Row(
          children: [
            Icon(Icons.house_outlined, color: Color(0xFF0E4775)),
            SizedBox(width: 8),
            Text(
              'InmoConecta',
              style: TextStyle(
                color: Color(0xFF0E4775),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          if (widget.repository != null)
            IconButton(
              tooltip: 'Actualizar catálogo',
              onPressed: _viewModel.cargando ? null : _viewModel.cargar,
              icon: const Icon(Icons.refresh),
            ),
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: widget.cerrarSesion ?? () => Navigator.pop(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.repository == null ? 'Hola, Andrés' : 'Bienvenido',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              Chip(
                avatar: const Icon(Icons.person_outline, size: 18),
                label: Text(widget.rol),
                backgroundColor: const Color(0xFFE2F4F3),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Propiedades disponibles',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: const Color(0xFF0E4775),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          _construirFiltros(),
          if (_viewModel.avisoLocal != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_viewModel.avisoLocal!, semanticsLabel: _viewModel.avisoLocal),
            ),
          if (_viewModel.avisoPreferencias != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_viewModel.avisoPreferencias!),
            ),
          if (widget.rol != 'Comprador') ...[
            const SizedBox(height: 16),
            _construirAccionesDelRol(),
          ],
          const SizedBox(height: 20),
          if (_viewModel.cargando)
            const Center(child: CircularProgressIndicator())
          else if (_viewModel.error != null)
            Column(
              children: [
                Text(_viewModel.error!),
                TextButton(
                  onPressed: _viewModel.cargar,
                  child: const Text('Reintentar'),
                ),
              ],
            )
          else if (_resultados.isEmpty)
            const _SinResultados()
          else
            ..._resultados.map(
              (propiedad) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _TarjetaPropiedad(
                  propiedad: propiedad,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (context) =>
                            DetallePropiedadPantalla(propiedad: propiedad, tasaRepository: widget.repository == null ? null : TasaCambioRepository.compartida),
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _construirFiltros() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              key: ValueKey('ciudad-$_ciudadSeleccionada'),
              initialValue: _ciudadSeleccionada,
              decoration: const InputDecoration(
                labelText: 'Ciudad',
                prefixIcon: Icon(Icons.location_on_outlined),
                border: OutlineInputBorder(),
              ),
              items: const ['Todas', 'Medellín', 'Envigado']
                  .map(
                    (ciudad) =>
                        DropdownMenuItem(value: ciudad, child: Text(ciudad)),
                  )
                  .toList(),
              onChanged: _viewModel.cargando || _viewModel.guardandoFiltros
                  ? null
                  : (ciudad) {
                      if (ciudad != null) {
                        _ciudadSeleccionada = ciudad;
                      }
                    },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: ValueKey('tipo-$_tipoSeleccionado'),
              initialValue: _tipoSeleccionado,
              decoration: const InputDecoration(
                labelText: 'Tipo de inmueble',
                prefixIcon: Icon(Icons.apartment_outlined),
                border: OutlineInputBorder(),
              ),
              items: const ['Todos', 'Apartamento', 'Casa']
                  .map(
                    (tipo) => DropdownMenuItem(value: tipo, child: Text(tipo)),
                  )
                  .toList(),
              onChanged: _viewModel.cargando || _viewModel.guardandoFiltros
                  ? null
                  : (tipo) {
                      if (tipo != null) {
                        _tipoSeleccionado = tipo;
                      }
                    },
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: _viewModel.cargando || _viewModel.guardandoFiltros
                    ? null
                    : _aplicarFiltros,
                icon: const Icon(Icons.search),
                label: const Text('Filtrar'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirAccionesDelRol() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        OutlinedButton.icon(
          onPressed: _viewModel.puedeEscribir ? _abrirFormularioPropiedad : null,
          icon: const Icon(Icons.add_home_outlined),
          label: const Text('Publicar propiedad'),
        ),
        if (widget.rol == 'Agente')
          OutlinedButton.icon(
            onPressed: _viewModel.cargando || _viewModel.error != null || _propiedades.isEmpty ? null : _abrirOportunidades,
            icon: const Icon(Icons.bar_chart_outlined),
            label: const Text('Oportunidades'),
          ),
      ],
    );
  }
}

class _TarjetaPropiedad extends StatelessWidget {
  const _TarjetaPropiedad({required this.propiedad, required this.onTap});

  final Propiedad propiedad;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 150,
              width: double.infinity,
              color: const Color(0xFFE2F4F3),
              child: Icon(
                propiedad.tipo == 'Casa'
                    ? Icons.house_outlined
                    : Icons.apartment_outlined,
                size: 76,
                color: const Color(0xFF0E4775),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          propiedad.titulo,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${propiedad.sector}, ${propiedad.ciudad}',
                    style: const TextStyle(color: Color(0xFF5D6670)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    propiedad.precio,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: const Color(0xFF0E4775),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 18,
                    runSpacing: 8,
                    children: [
                      _DatoPropiedad(
                        icono: Icons.bed_outlined,
                        texto: '${propiedad.habitaciones} hab',
                      ),
                      _DatoPropiedad(
                        icono: Icons.bathtub_outlined,
                        texto: '${propiedad.banos} baños',
                      ),
                      _DatoPropiedad(
                        icono: Icons.square_foot,
                        texto: '${propiedad.area} m²',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DatoPropiedad extends StatelessWidget {
  const _DatoPropiedad({required this.icono, required this.texto});

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icono, size: 20, color: const Color(0xFF5D6670)),
        const SizedBox(width: 5),
        Text(texto),
      ],
    );
  }
}

class _SinResultados extends StatelessWidget {
  const _SinResultados();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(Icons.search_off, size: 64, color: Color(0xFF5D6670)),
          SizedBox(height: 12),
          Text('No hay propiedades con los filtros seleccionados.'),
        ],
      ),
    );
  }
}
