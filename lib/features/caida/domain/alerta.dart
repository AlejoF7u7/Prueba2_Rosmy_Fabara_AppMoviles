import '../../ubicacion/domain/posicion.dart';

class Alerta {
  const Alerta({
    required this.id,
    required this.andinistaId,
    required this.detectadaEn,
    this.posicion,
    this.atendida = false,
  });

  final String id;
  final String andinistaId;
  final DateTime detectadaEn;

  /// Puede faltar si el GPS todavía no daba posición. La alerta sale igual.
  final Posicion? posicion;
  final bool atendida;
}
