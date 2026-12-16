import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/fallo.dart';
import '../domain/alerta.dart';
import '../domain/alerta_repository.dart';

class AlertaEstado {
  const AlertaEstado({this.pendiente, this.error});

  final Alerta? pendiente;
  final String? error;
}

/// Lado del rescatista: escucha las alertas en tiempo real.
class AlertaCubit extends Cubit<AlertaEstado> {
  AlertaCubit(this._repositorio, {required String andinistaId})
      : super(const AlertaEstado()) {
    _suscripcion = _repositorio.observarPendiente(andinistaId).listen(
          (alerta) => emit(AlertaEstado(pendiente: alerta)),
          // Si se corta la conexión, la alerta que ya llegó sigue visible.
          onError: (Object _) => emit(
            AlertaEstado(
              pendiente: state.pendiente,
              error: 'Sin conexión con las alertas. Reconectando…',
            ),
          ),
        );
  }

  final AlertaRepository _repositorio;
  late final StreamSubscription<Alerta?> _suscripcion;

  Future<void> atender() async {
    final alerta = state.pendiente;
    if (alerta == null) return;
    try {
      await _repositorio.marcarAtendida(alerta.id);
    } catch (error) {
      if (isClosed) return;
      emit(AlertaEstado(pendiente: state.pendiente, error: mensajeDe(error)));
    }
  }

  @override
  Future<void> close() async {
    await _suscripcion.cancel();
    return super.close();
  }
}
