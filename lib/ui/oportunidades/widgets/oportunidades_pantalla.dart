import '../../../data/repository/oportunidades_repository.dart';

import 'package:appflutter/config/dependencias_demo.dart';
import 'package:appflutter/ui/core/formato_moneda.dart';

import '../view_model/oportunidades_view_model.dart';

import 'package:flutter/material.dart';
import 'package:appflutter/domain/models/oportunidad.dart';
import 'package:appflutter/domain/models/propiedad.dart';
import 'package:appflutter/ui/registro_oportunidad/widgets/registro_oportunidad_pantalla.dart';

class OportunidadesPantalla extends StatefulWidget {
  const OportunidadesPantalla({
    super.key,
    required this.rol,
    this.repository,
    required this.propiedades,
  });

  final OportunidadesRepository? repository;
  final String rol;
  final List<Propiedad> propiedades;

  @override
  State<OportunidadesPantalla> createState() => _OportunidadesPantallaState();
}

class _OportunidadesPantallaState extends State<OportunidadesPantalla> {
  late final OportunidadesViewModel _viewModel;
  List<Oportunidad> get _oportunidades => _viewModel.oportunidades;
  @override
  void initState() {
    super.initState();
    _viewModel = widget.repository == null
        ? DependenciasDemo.oportunidades(widget.propiedades)
        : OportunidadesViewModel(widget.repository!);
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

  Future<void> _abrirRegistro([Oportunidad? oportunidad]) async {
    if (_viewModel.desdeCache && oportunidad != null) {
      await showDialog<void>(context: context, builder: (context) => AlertDialog(
        title: Text(oportunidad.propiedad.titulo),
        content: Text('Solo consulta · copia local\n'
          'Venta: ${formatearPesos(oportunidad.precioVenta)}\n'
          'Comisión: ${formatearPesos(oportunidad.comisionTotal)}\n'
          'Captadora: ${oportunidad.captador} (${oportunidad.porcentajeCaptador}%)\n'
          'Colocadora: ${oportunidad.colocador} (${oportunidad.porcentajeColocador}%)\n'
          'Estado: ${oportunidad.estado}'),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar'))],
      ));
      return;
    }
    if (!_viewModel.puedeEscribir) return;
    final resultado = await Navigator.push<Oportunidad>(
      context,
      MaterialPageRoute<Oportunidad>(
        builder: (context) => RegistroOportunidadPantalla(
          propiedades: widget.propiedades,
          oportunidad: oportunidad,
          guardar: (resultado) =>
              _viewModel.guardar(resultado, anterior: oportunidad),
        ),
      ),
    );

    if (!mounted || resultado == null) {
      return;
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Oportunidad guardada.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (widget.repository != null)
            IconButton(
              tooltip: 'Actualizar oportunidades',
              onPressed: _viewModel.cargando ? null : _viewModel.cargar,
              icon: const Icon(Icons.refresh),
            ),
        ],
        titleSpacing: 0,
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
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            'Oportunidades',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: const Color(0xFF0E4775),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Selecciona una oportunidad para revisar el cálculo',
            style: TextStyle(color: Color(0xFF5D6670)),
          ),
          const SizedBox(height: 18),
          if (_viewModel.avisoLocal != null) Text(_viewModel.avisoLocal!),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: Color(0xFFE2F4F3),
                    child: Icon(
                      Icons.bar_chart,
                      color: Color(0xFF25A7A3),
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    '${_oportunidades.length}',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: const Color(0xFF0E4775),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(child: Text('oportunidades registradas')),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 50,
            child: FilledButton.icon(
              onPressed: !_viewModel.puedeEscribir || widget.propiedades.isEmpty ? null : _abrirRegistro,
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('Nueva oportunidad'),
            ),
          ),
          const SizedBox(height: 18),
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
          else if (_oportunidades.isEmpty)
            const Text('Aún no tienes oportunidades registradas.')
          else
            ..._oportunidades.map(
              (oportunidad) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _TarjetaOportunidad(
                  oportunidad: oportunidad,
                  onTap: () => _abrirRegistro(oportunidad),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TarjetaOportunidad extends StatelessWidget {
  const _TarjetaOportunidad({required this.oportunidad, required this.onTap});

  final Oportunidad oportunidad;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final esRegistrada = oportunidad.estado == 'Registrada';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: esRegistrada
                        ? const Color(0xFFE2F4F3)
                        : const Color(0xFFE5F1FA),
                    child: Icon(
                      oportunidad.propiedad.tipo == 'Casa'
                          ? Icons.house_outlined
                          : Icons.apartment_outlined,
                      color: esRegistrada
                          ? const Color(0xFF25A7A3)
                          : const Color(0xFF0E4775),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          oportunidad.propiedad.titulo,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Chip(
                          visualDensity: VisualDensity.compact,
                          label: Text(oportunidad.estado),
                          backgroundColor: esRegistrada
                              ? const Color(0xFFE2F4F3)
                              : const Color(0xFFE5F1FA),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 16),
              _DatoOportunidad(
                icono: Icons.person_outline,
                etiqueta: 'Captadora',
                valor: oportunidad.captador,
              ),
              const SizedBox(height: 10),
              _DatoOportunidad(
                icono: Icons.people_outline,
                etiqueta: 'Colocadora',
                valor: oportunidad.colocador,
              ),
              const SizedBox(height: 10),
              _DatoOportunidad(
                icono: Icons.monetization_on_outlined,
                etiqueta: 'Comisión',
                valor: formatearPesos(oportunidad.comisionTotal),
                destacar: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DatoOportunidad extends StatelessWidget {
  const _DatoOportunidad({
    required this.icono,
    required this.etiqueta,
    required this.valor,
    this.destacar = false,
  });

  final IconData icono;
  final String etiqueta;
  final String valor;
  final bool destacar;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icono, size: 22, color: const Color(0xFF5D6670)),
        const SizedBox(width: 10),
        Text('$etiqueta: ', style: const TextStyle(color: Color(0xFF5D6670))),
        Expanded(
          child: Text(
            valor,
            style: TextStyle(
              color: destacar ? const Color(0xFF0E4775) : null,
              fontWeight: destacar ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }
}
