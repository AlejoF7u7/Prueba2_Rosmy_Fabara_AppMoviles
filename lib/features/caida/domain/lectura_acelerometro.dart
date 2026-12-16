import 'dart:math' as math;

enum OrigenLectura { real, simulada }

/// Una lectura del acelerómetro en m/s², con la gravedad incluida.
class LecturaAcelerometro {
  const LecturaAcelerometro({
    required this.x,
    required this.y,
    required this.z,
    required this.instante,
    required this.origen,
  });

  final double x;
  final double y;
  final double z;
  final DateTime instante;
  final OrigenLectura origen;

  /// Largo del vector. No depende de cómo esté girado el teléfono: quieto,
  /// siempre ronda 9,8.
  double get magnitud => math.sqrt(x * x + y * y + z * z);
}
