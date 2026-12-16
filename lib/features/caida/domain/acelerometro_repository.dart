import 'lectura_acelerometro.dart';

/// Lo único que necesita quien consume lecturas.
abstract interface class AcelerometroRepository {
  Stream<LecturaAcelerometro> observar();
}

/// Elige la fuente y maneja el simulador. Solo lo usa "Ajustes del sensor".
abstract interface class ControlSensor {
  OrigenLectura get origen;

  void usar(OrigenLectura origen);

  void fijarValorSimulado(double valor);

  void simularCaida();
}
