import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/formato_moneda.dart';
import '../../../../data/repository/tasa_cambio_repository.dart';
import '../../../../domain/models/tasa_cambio.dart';

class ReferenciaDolares extends StatefulWidget {
  const ReferenciaDolares({
    super.key,
    required this.precioPesos,
    required this.repository,
  });
  final num precioPesos;
  final TasaCambioRepository repository;
  @override
  State<ReferenciaDolares> createState() => _ReferenciaDolaresState();
}

class _ReferenciaDolaresState extends State<ReferenciaDolares> {
  late Future<TasaCambio> _consulta;
  @override
  void initState() {
    super.initState();
    _consulta = widget.repository.consultar();
  }

  Future<void> _abrirFuente() async {
    try {
      if (await launchUrl(Uri.parse('https://www.exchangerate-api.com'))) {
        return;
      }
    } catch (_) {
      /* Mostrar una explicación sin afectar el detalle. */
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo abrir la fuente. Visita www.exchangerate-api.com.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Referencia en dólares',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          FutureBuilder<TasaCambio>(
            future: _consulta,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Row(
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 10),
                    Expanded(child: Text('Consultando tasa de cambio…')),
                  ],
                );
              }
              final tasa = snapshot.data;
              if (snapshot.hasError || tasa == null) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tasa no disponible. Revisa la conexión. El precio en pesos sigue vigente.',
                    ),
                    TextButton(
                      onPressed: () => setState(() {
                        _consulta = widget.repository.consultar();
                      }),
                      child: const Text('Reintentar tasa'),
                    ),
                  ],
                );
              }
              final fecha = tasa.fecha.toIso8601String().substring(0, 10);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '≈ USD ${formatearPesos(tasa.convertirPesos(widget.precioPesos)).substring(2)}',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(color: const Color(0xFF0E4775)),
                  ),
                  Text(
                    '1 USD = ${tasa.pesosPorDolar.toStringAsFixed(2)} COP · $fecha (UTC)',
                  ),
                  const Text(
                    'Valor orientativo. No modifica el precio ni las comisiones.',
                  ),
                ],
              );
            },
          ),
          TextButton(
            onPressed: _abrirFuente,
            child: const Text('Tasas: ExchangeRate-API'),
          ),
        ],
      ),
    ),
  );
}
