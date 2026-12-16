import 'lectura_acelerometro.dart';

class ParametrosCaida {
  const ParametrosCaida({
    this.umbralAire = 3,
    this.tiempoMinimoEnAire = const Duration(milliseconds: 100),
    this.umbralGolpe = 25,
    this.ventanaGolpe = const Duration(seconds: 1),
  });

  /// Por debajo de este valor (m/s²), el teléfono va en el aire.
  final double umbralAire;

  /// Tiempo seguido en el aire para no confundirlo con una lectura suelta.
  final Duration tiempoMinimoEnAire;

  /// Por encima de este valor (m/s²) se considera un golpe.
  final double umbralGolpe;

  /// Plazo para que llegue el golpe después del tramo en el aire.
  final Duration ventanaGolpe;
}

/// Reconoce la secuencia de una caída: casi sin aceleración y luego un golpe.
///
/// Es Dart puro. No sabe si la lectura viene del sensor o del simulador.
class DetectorCaida {
  DetectorCaida([this.parametros = const ParametrosCaida()]);

  final ParametrosCaida parametros;

  DateTime? _inicioEnAire;
  DateTime? _ultimoEnAire;

  /// Devuelve true en la lectura que completa la caída.
  bool procesar(LecturaAcelerometro lectura) {
    final ahora = lectura.instante;

    if (lectura.magnitud < parametros.umbralAire) {
      final inicio = _inicioEnAire ??= ahora;
      if (ahora.difference(inicio) >= parametros.tiempoMinimoEnAire) {
        _ultimoEnAire = ahora;
      }
      return false;
    }

    _inicioEnAire = null;
    final ultimoEnAire = _ultimoEnAire;
    if (ultimoEnAire == null) return false;

    if (ahora.difference(ultimoEnAire) > parametros.ventanaGolpe) {
      _ultimoEnAire = null;
      return false;
    }
    if (lectura.magnitud > parametros.umbralGolpe) {
      reiniciar();
      return true;
    }
    return false;
  }

  void reiniciar() {
    _inicioEnAire = null;
    _ultimoEnAire = null;
  }
}
