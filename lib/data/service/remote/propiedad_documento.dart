import '../../../domain/models/propiedad.dart';

/// El precio se guarda como pesos enteros, sin símbolos de presentación.
class PropiedadDocumento {
  static Map<String, dynamic> convertir(Propiedad p, String uid) => {
    'titulo': p.titulo,
    'ciudad': p.ciudad,
    'sector': p.sector,
    'tipo': p.tipo,
    'precioPesos': int.parse(p.precio.replaceAll(RegExp(r'\D'), '')),
    'habitaciones': p.habitaciones,
    'banos': p.banos,
    'area': p.area,
    'descripcion': p.descripcion,
    'responsable': p.responsable,
    'creadoPor': uid,
  };

  static Propiedad leer(String id, Map<String, dynamic> datos) {
    String texto(String clave) {
      final valor = datos[clave];
      if (valor is! String || valor.trim().isEmpty) {
        throw FormatException('Campo inválido: $clave');
      }
      return valor;
    }

    int numero(String clave) {
      final valor = datos[clave];
      if (valor is! int || valor <= 0) {
        throw FormatException('Campo inválido: $clave');
      }
      return valor;
    }

    final precio = numero('precioPesos')
        .toString()
        .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.');
    return Propiedad(
      id: id,
      titulo: texto('titulo'),
      ciudad: texto('ciudad'),
      sector: texto('sector'),
      tipo: texto('tipo'),
      precio: '\$ $precio',
      habitaciones: numero('habitaciones'),
      banos: numero('banos'),
      area: numero('area'),
      descripcion: texto('descripcion'),
      responsable: texto('responsable'),
    );
  }
}
