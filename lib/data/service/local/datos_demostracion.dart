import 'package:appflutter/domain/models/propiedad.dart';
import 'package:appflutter/domain/models/oportunidad.dart';

/// Datos temporales del primer entregable. No representan persistencia.
class DatosDemostracion {
  static const List<Propiedad> propiedades = [
    Propiedad(
      titulo: 'Apartamento moderno en Laureles',
      ciudad: 'Medellín',
      sector: 'Laureles',
      tipo: 'Apartamento',
      precio: r'$ 480.000.000',
      habitaciones: 3,
      banos: 2,
      area: 96,
      descripcion:
          'Apartamento iluminado con balcón, cocina abierta y excelente '
          'ubicación cerca de parques y servicios.',
      responsable: 'Andrés Gómez',
    ),
    Propiedad(
      titulo: 'Casa familiar en Envigado',
      ciudad: 'Envigado',
      sector: 'Loma de Las Brujas',
      tipo: 'Casa',
      precio: r'$ 720.000.000',
      habitaciones: 4,
      banos: 3,
      area: 180,
      descripcion:
          'Casa amplia con zona verde, espacios familiares y acceso cercano '
          'a servicios y vías principales.',
      responsable: 'Andrés Gómez',
    ),
  ];

  static List<Oportunidad> oportunidades(List<Propiedad> propiedades) {
    return [
      Oportunidad(
        propiedad: propiedades.first,
        captador: 'Laura Martínez',
        colocador: 'Julián López',
        precioVenta: 480000000,
        comisionTotal: 24000000,
        porcentajeCaptador: 50,
        porcentajeColocador: 50,
        estado: 'Registrada',
      ),
      Oportunidad(
        propiedad: propiedades.length > 1 ? propiedades[1] : propiedades.first,
        captador: 'Andrés Gómez',
        colocador: 'Carolina Ruiz',
        precioVenta: 720000000,
        comisionTotal: 36000000,
        porcentajeCaptador: 50,
        porcentajeColocador: 50,
        estado: 'Reservada',
      ),
    ];
  }
}
