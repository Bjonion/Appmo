import 'package:appflutter/domain/models/propiedad.dart';
import 'package:appflutter/data/repository/propiedades_repository.dart';
import 'package:appflutter/data/repository/oportunidades_repository.dart';
import 'package:appflutter/data/service/local/propiedades_memoria_service.dart';
import 'package:appflutter/data/service/local/oportunidades_memoria_service.dart';
import 'package:appflutter/ui/catalogo/view_model/catalogo_view_model.dart';
import 'package:appflutter/ui/oportunidades/view_model/oportunidades_view_model.dart';

/// Mantiene el ciclo de vida original: los datos se reinician al reabrir la ruta.
/// Este es el punto de composición que sustituiremos al conectar Firebase.
class DependenciasDemo {
  static CatalogoViewModel catalogo() =>
      CatalogoViewModel(PropiedadesRepository(PropiedadesMemoriaService()));
  static OportunidadesViewModel oportunidades(List<Propiedad> propiedades) =>
      OportunidadesViewModel(
        OportunidadesRepository(OportunidadesMemoriaService(propiedades)),
      );
}
