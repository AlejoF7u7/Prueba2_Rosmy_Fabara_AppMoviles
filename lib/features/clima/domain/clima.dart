class Clima {
  const Clima({
    required this.temperatura,
    required this.sensacion,
    required this.viento,
    required this.rafagas,
    required this.descripcion,
    required this.consultadoEn,
  });

  /// Temperaturas en °C y viento en km/h.
  final double temperatura;
  final double sensacion;
  final double viento;
  final double rafagas;
  final String descripcion;
  final DateTime consultadoEn;
}
