class Posicion {
  const Posicion({
    required this.latitud,
    required this.longitud,
    required this.registradaEn,
    this.altitud,
  });

  final double latitud;
  final double longitud;

  /// Metros sobre el nivel del mar, si el GPS la entrega.
  final double? altitud;
  final DateTime registradaEn;
}
