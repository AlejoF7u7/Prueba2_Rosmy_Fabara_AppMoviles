import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/fallo.dart';
import '../../ubicacion/domain/posicion.dart';
import '../domain/clima.dart';
import '../domain/clima_repository.dart';

class ClimaEstado {
  const ClimaEstado({this.clima, this.cargando = false, this.error});

  final Clima? clima;
  final bool cargando;
  final String? error;
}

class ClimaCubit extends Cubit<ClimaEstado> {
  ClimaCubit(this._repositorio) : super(const ClimaEstado());

  final ClimaRepository _repositorio;

  Future<void> consultar(Posicion posicion) async {
    if (state.cargando) return;
    emit(ClimaEstado(clima: state.clima, cargando: true));
    try {
      final clima = await _repositorio.consultar(posicion);
      if (!isClosed) emit(ClimaEstado(clima: clima));
    } catch (error) {
      // Si falla, se conserva el último clima: la pantalla muestra su hora.
      if (!isClosed) {
        emit(ClimaEstado(clima: state.clima, error: mensajeDe(error)));
      }
    }
  }
}
