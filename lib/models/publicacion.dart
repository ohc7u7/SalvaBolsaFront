/// Publicación de bolsas del comercio (#22; RF-08 y RF-10).
library;

/// Datos del paso 1 para publicar bolsas (PublicacionBorrador en el
/// contrato).
class DatosPublicacion {
  const DatosPublicacion({
    required this.plantillaId,
    required this.cantidad,
    required this.valorMinimoGarantizado,
    required this.precioRemate,
    required this.ventanaInicio,
    required this.ventanaFin,
  });
  final String plantillaId;
  final int cantidad;

  /// Pesos chilenos, sin decimales.
  final int valorMinimoGarantizado, precioRemate;
  final DateTime ventanaInicio, ventanaFin;

  factory DatosPublicacion.fromJson(Map<String, dynamic> j) => DatosPublicacion(
    plantillaId: j['plantillaId'] as String,
    cantidad: (j['cantidad'] as num).toInt(),
    valorMinimoGarantizado: (j['valorMinimoGarantizado'] as num).toInt(),
    precioRemate: (j['precioRemate'] as num).toInt(),
    ventanaInicio: DateTime.parse(j['ventanaInicio'] as String),
    ventanaFin: DateTime.parse(j['ventanaFin'] as String),
  );
}

/// Datos copiados de una publicación anterior, para hoy. No publica nada.
class BorradorSimilar {
  const BorradorSimilar({
    required this.publicacionOrigenId,
    required this.borrador,
    required this.horarioValido,
  });
  final String publicacionOrigenId;
  final DatosPublicacion borrador;

  /// false si el horario copiado ya terminó hoy.
  final bool horarioValido;

  factory BorradorSimilar.fromJson(Map<String, dynamic> j) => BorradorSimilar(
    publicacionOrigenId: j['publicacionOrigenId'] as String,
    borrador: DatosPublicacion.fromJson(j['borrador'] as Map<String, dynamic>),
    horarioValido: j['horarioValido'] as bool,
  );
}
