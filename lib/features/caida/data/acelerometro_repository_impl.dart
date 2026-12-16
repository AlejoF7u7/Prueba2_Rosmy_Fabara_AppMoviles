import 'dart:async';

import '../../../core/error/fallo.dart';
import '../domain/acelerometro_repository.dart';
import '../domain/lectura_acelerometro.dart';
import 'fuente_acelerometro.dart';
import 'fuente_simulada.dart';

/// Une las dos fuentes en un solo stream. Quien escucha no se entera del
/// cambio: sigue recibiendo lecturas por el mismo canal.
class AcelerometroRepositoryImpl
    implements AcelerometroRepository, ControlSensor {
  AcelerometroRepositoryImpl({
    required FuenteAcelerometro real,
    required FuenteSimulada simulada,
  })  : _real = real,
        _simulada = simulada;

  final FuenteAcelerometro _real;
  final FuenteSimulada _simulada;

  late final StreamController<LecturaAcelerometro> _salida =
      StreamController<LecturaAcelerometro>.broadcast(
    onListen: _conectar,
    onCancel: _desconectar,
  );
  StreamSubscription<LecturaAcelerometro>? _suscripcion;
  OrigenLectura _origen = OrigenLectura.real;

  @override
  OrigenLectura get origen => _origen;

  @override
  Stream<LecturaAcelerometro> observar() => _salida.stream;

  @override
  void usar(OrigenLectura origen) {
    if (origen == _origen) return;
    _origen = origen;
    if (_salida.hasListener) {
      _desconectar();
      _conectar();
    }
  }

  @override
  void fijarValorSimulado(double valor) => _simulada.fijarValor(valor);

  @override
  void simularCaida() => _simulada.simularCaida();

  void _conectar() {
    final fuente = switch (_origen) {
      OrigenLectura.real => _real,
      OrigenLectura.simulada => _simulada,
    };
    _suscripcion = fuente.lecturas().listen(
      _salida.add,
      onError: (Object _) => _salida.addError(
        const Fallo('Este teléfono no entrega lecturas del acelerómetro.'),
      ),
    );
  }

  void _desconectar() {
    unawaited(_suscripcion?.cancel());
    _suscripcion = null;
  }
}
