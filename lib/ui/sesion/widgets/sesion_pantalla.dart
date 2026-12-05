import '../../../data/repository/preferencias_catalogo_repository.dart';
import '../../../data/repository/oportunidades_repository.dart';
import '../../../data/repository/propiedades_repository.dart';

import 'package:flutter/material.dart';

import '../../acceso/widgets/acceso_pantalla.dart';
import '../../catalogo/widgets/catalogo_pantalla.dart';
import '../view_model/sesion_view_model.dart';

class SesionPantalla extends StatelessWidget {
  const SesionPantalla({
    super.key,
    required this.sesion,
    this.propiedades,
    this.preferencias,
    this.oportunidades,
  });
  final PropiedadesRepository Function(String uid)? propiedades;
  final OportunidadesRepository Function(String uid)? oportunidades;
  final SesionViewModel sesion;
  final PreferenciasCatalogoRepository Function(String uid)? preferencias;

  Future<void> _salir(BuildContext context) async {
    try {
      await sesion.salir();
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No fue posible cerrar sesión. Intenta de nuevo.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: sesion,
    builder: (context, _) {
      if (sesion.cargando) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (sesion.error != null) {
        return Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(sesion.error!, textAlign: TextAlign.center),
                  TextButton(
                    onPressed: sesion.reintentar,
                    child: const Text('Reintentar'),
                  ),
                  TextButton(
                    onPressed: () => _salir(context),
                    child: const Text('Cerrar sesión'),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      final perfil = sesion.perfil;
      if (perfil == null) {
        return AccesoPantalla(
          ingresar: sesion.ingresar,
          registrar: sesion.registrar,
        );
      }
      // Un navegador por identidad elimina todas las rutas privadas al salir.
      return Navigator(
        key: ValueKey('${perfil.id}:${perfil.rol}'),
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (context) => CatalogoPantalla(
            rol: perfil.rol,
            repository: propiedades?.call(perfil.id),
            preferencias: preferencias?.call(perfil.id),
            oportunidadesRepository: oportunidades?.call(perfil.id),
            cerrarSesion: () => _salir(context),
          ),
        ),
      );
    },
  );
}
