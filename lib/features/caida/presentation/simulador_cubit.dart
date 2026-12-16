import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/acelerometro_repository.dart';
import '../domain/lectura_acelerometro.dart';

class SimuladorEstado {
  const SimuladorEstado({required this.origen, this.valor = 9.8});

  final OrigenLectura origen;
  final double valor;

  bool get activo => origen == OrigenLectura.simulada;
}

class SimuladorCubit extends Cubit<SimuladorEstado> {
  SimuladorCubit(this._control)
      : super(SimuladorEstado(origen: _control.origen)) {
    _control.fijarValorSimulado(state.valor);
  }

  final ControlSensor _control;

  void usar(OrigenLectura origen) {
    _control.usar(origen);
    emit(SimuladorEstado(origen: origen, valor: state.valor));
  }

  void moverDeslizante(double valor) {
    _control.fijarValorSimulado(valor);
    emit(SimuladorEstado(origen: state.origen, valor: valor));
  }

  void simularCaida() {
    _control.simularCaida();
    emit(SimuladorEstado(origen: state.origen));
  }
}
