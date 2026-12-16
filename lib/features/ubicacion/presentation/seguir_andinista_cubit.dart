import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/posicion.dart';
import '../domain/ubicacion_repository.dart';

class SeguirAndinistaEstado {
  const SeguirAndinistaEstado({this.posicion, this.error});

  final Posicion? posicion;
  final String? error;
}

/// Lado del rescatista: recibe la posición compartida en tiempo real.
class SeguirAndinistaCubit extends Cubit<SeguirAndinistaEstado> {
  SeguirAndinistaCubit(
    UbicacionRepository repositorio, {
    required String andinistaId,
  }) : super(const SeguirAndinistaEstado()) {
    _suscripcion = repositorio.observarCompartida(andinistaId).listen(
          (posicion) => emit(SeguirAndinistaEstado(posicion: posicion)),
          onError: (Object _) => emit(
            SeguirAndinistaEstado(
              posicion: state.posicion,
              error: 'Sin conexión. Se muestra la última posición recibida.',
            ),
          ),
        );
  }

  late final StreamSubscription<Posicion?> _suscripcion;

  @override
  Future<void> close() async {
    await _suscripcion.cancel();
    return super.close();
  }
}
