import '../domain/lectura_acelerometro.dart';
import 'fuente_acelerometro.dart';

/// Emite lecturas al mismo ritmo que el sensor real (una cada 20 ms).
class FuenteSimulada implements FuenteAcelerometro {
  static const periodo = Duration(milliseconds: 20);
  static const gravedad = 9.8;

  /// Guion de "Simular caída": quieto, en el aire, golpe y quieto otra vez.
  static const _guion = [
    (muestras: 10, valor: gravedad),
    (muestras: 20, valor: 0.4),
    (muestras: 6, valor: 32.0),
  ];

  double _valor = gravedad;
  final List<double> _pendientes = [];

  void fijarValor(double valor) {
    _pendientes.clear();
    _valor = valor;
  }

  void simularCaida() {
    _valor = gravedad;
    _pendientes.clear();
    for (final tramo in _guion) {
      _pendientes.addAll(List.filled(tramo.muestras, tramo.valor));
    }
  }

  @override
  Stream<LecturaAcelerometro> lecturas() => Stream.periodic(
        periodo,
        (_) => LecturaAcelerometro(
          x: 0,
          y: 0,
          z: _pendientes.isEmpty ? _valor : _pendientes.removeAt(0),
          instante: DateTime.now(),
          origen: OrigenLectura.simulada,
        ),
      );
}
