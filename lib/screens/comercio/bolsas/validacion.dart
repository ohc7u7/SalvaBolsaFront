import '../../../models/publicacion.dart';
import '../../../services/formato.dart';

const bolsas = '/comercio/bolsas';

/// Lo que está escrito en pantalla. Las horas son "HH:MM" de hoy en Chile.
class FormularioPublicacion {
  FormularioPublicacion({
    this.plantillaId = '',
    this.cantidad = '',
    this.valorMinimo = '',
    this.precio = '',
    this.inicio = '',
    this.fin = '',
  });

  /// Un producto archivado no se puede usar: queda sin elegir.
  factory FormularioPublicacion.de(
    BorradorSimilar similar,
    Iterable<String> activas,
  ) {
    final b = similar.borrador;
    return FormularioPublicacion(
      plantillaId: activas.contains(b.plantillaId) ? b.plantillaId : '',
      cantidad: '${b.cantidad}',
      valorMinimo: '${b.valorMinimoGarantizado}',
      precio: '${b.precioRemate}',
      inicio: horaDeCampo(b.ventanaInicio),
      fin: horaDeCampo(b.ventanaFin),
    );
  }

  String plantillaId, cantidad, valorMinimo, precio, inicio, fin;
}

/// Campos en el orden de la página.
const camposPublicacion = [
  'plantillaId',
  'cantidad',
  'valorMinimo',
  'precio',
  'inicio',
  'fin',
];

const _formatoHora = 'Escribe la hora en formato de 24 horas. Ejemplo: 19:00.';

/// Reglas de la publicación que se pueden revisar sin conocer la hora de
/// cierre del local.
Map<String, String> validarPublicacion(
  FormularioPublicacion f,
  DateTime ahora,
) {
  final errores = <String, String>{};
  final cantidad = leerPesos(f.cantidad);
  final valor = leerPesos(f.valorMinimo);
  final precio = leerPesos(f.precio);
  final inicio = leerHora(f.inicio), fin = leerHora(f.fin);

  if (f.plantillaId.isEmpty) {
    errores['plantillaId'] = 'Elige un producto guardado.';
  }
  if (cantidad == null) {
    errores['cantidad'] = 'Escribe una cantidad entera de 1 o más.';
  }
  if (valor == null) {
    errores['valorMinimo'] =
        'Escribe un valor entero mayor que 0. Ejemplo: 9.500.';
  }
  if (precio == null) {
    errores['precio'] = 'Escribe un precio entero mayor que 0. Ejemplo: 2.990.';
  } else if (valor != null && precio * 2 > valor) {
    errores['precio'] = 'El descuento debe ser de al menos 50 %.';
  }

  if (f.inicio.trim().isEmpty) {
    errores['inicio'] = 'Elige la hora de inicio.';
  } else if (inicio == null) {
    errores['inicio'] = _formatoHora;
  }
  if (f.fin.trim().isEmpty) {
    errores['fin'] = 'Elige la hora de fin.';
  } else if (fin == null) {
    errores['fin'] = _formatoHora;
  } else if (inicio != null && fin.compareTo(inicio) <= 0) {
    errores['fin'] = 'El fin debe ser después del inicio.';
  } else if (fin.compareTo(horaDeCampo(ahora)) <= 0) {
    errores['fin'] = 'Este horario ya terminó hoy. Elige uno nuevo.';
  }
  return errores;
}

/// Descuento y total. Null si los números aún no sirven.
({int descuento, int total})? resumenPublicacion(FormularioPublicacion f) {
  final cantidad = leerPesos(f.cantidad);
  final valor = leerPesos(f.valorMinimo);
  final precio = leerPesos(f.precio);
  if (cantidad == null || valor == null || precio == null || precio >= valor) {
    return null;
  }
  // Hacia abajo: 49,9 % no debe verse como 50 %.
  return (descuento: (valor - precio) * 100 ~/ valor, total: cantidad * precio);
}
