import 'package:appflutter/domain/models/propiedad.dart';

class FormularioPropiedadViewModel {
  String? validarObligatorio(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Campo obligatorio';
    }
    return null;
  }

  String? validarNumeroPositivo(String? valor) {
    final errorObligatorio = validarObligatorio(valor);
    if (errorObligatorio != null) {
      return errorObligatorio;
    }

    final numero = int.tryParse(valor!.trim());
    if (numero == null || numero <= 0) {
      return 'Ingresa un valor mayor que cero';
    }
    return null;
  }

  String formatearPrecio(String valor) {
    final digitos = valor.replaceAll(RegExp(r'\D'), '');
    final grupos = <String>[];

    for (var fin = digitos.length; fin > 0; fin -= 3) {
      var inicio = fin - 3;
      if (inicio < 0) {
        inicio = 0;
      }
      grupos.insert(0, digitos.substring(inicio, fin));
    }

    return r'$ ' + grupos.join('.');
  }

  Propiedad crear({
    String id = '',
    required String titulo,
    required String ciudad,
    required String sector,
    required String tipo,
    required String precio,
    required String habitaciones,
    required String banos,
    required String area,
    required String descripcion,
    required String responsable,
  }) => Propiedad(
    id: id,
    titulo: titulo.trim(),
    ciudad: ciudad,
    sector: sector.trim(),
    tipo: tipo,
    precio: formatearPrecio(precio),
    habitaciones: int.parse(habitaciones.trim()),
    banos: int.parse(banos.trim()),
    area: int.parse(area.trim()),
    descripcion: descripcion.trim(),
    responsable: responsable.trim(),
  );
}
