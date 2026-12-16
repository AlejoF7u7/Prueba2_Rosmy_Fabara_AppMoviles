import 'package:sensors_plus/sensors_plus.dart';

import '../domain/lectura_acelerometro.dart';
import 'fuente_acelerometro.dart';

class FuenteReal implements FuenteAcelerometro {
  /// accelerometerEventStream incluye la gravedad. Con
  /// userAccelerometerEventStream el teléfono quieto marcaría 0 y parecería
  /// que está cayendo.
  @override
  Stream<LecturaAcelerometro> lecturas() => accelerometerEventStream(
        samplingPeriod: SensorInterval.gameInterval,
      ).map(
        (evento) => LecturaAcelerometro(
          x: evento.x,
          y: evento.y,
          z: evento.z,
          instante: evento.timestamp,
          origen: OrigenLectura.real,
        ),
      );
}
