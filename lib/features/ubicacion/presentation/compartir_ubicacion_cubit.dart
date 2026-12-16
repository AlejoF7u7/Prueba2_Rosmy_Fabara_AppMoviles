import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/fallo.dart';
import '../domain/posicion.dart';
import '../domain/ubicacion_repository.dart';

class CompartirUbicacionEstado {
  const CompartirUbicacionEstado({
    this.posicion,
    this.compartidaEn,
    this.error,
  });

  final Posicion? posicion;

  /// Momento del último envío que sí llegó al servidor.
  final DateTime? compartidaEn;
  final String? error;
}

/// Lado del andinista: lee el GPS y guarda su posición cada
/// [intervaloEnvio] (15 segundos). La primera se guarda apenas llega.
class CompartirUbicacionCubit extends Cubit<CompartirUbicacionEstado> {
  CompartirUbicacionCubit(
    this._repositorio, {
    required this.andinistaId,
    this.intervaloEnvio = const Duration(seconds: 15),
  }) : super(const CompartirUbicacionEstado()) {
    iniciar();
  }

  final UbicacionRepository _repositorio;
  final String andinistaId;
  final Duration intervaloEnvio;
  StreamSubscription<Posicion>? _suscripcion;
  Timer? _reloj;
  bool _activo = false;

  void iniciar() {
    _activo = true;
    unawaited(_suscripcion?.cancel());
    _suscripcion = _repositorio.observarGps().listen(
          _alLeerGps,
          onError: (Object error) => emit(
            CompartirUbicacionEstado(
              posicion: state.posicion,
              compartidaEn: state.compartidaEn,
              error: mensajeDe(error),
            ),
          ),
        );
    _reloj?.cancel();
    _reloj = Timer.periodic(intervaloEnvio, (_) {
      final posicion = state.posicion;
      if (posicion != null) unawaited(_compartir(posicion));
    });
  }

  void _alLeerGps(Posicion posicion) {
    if (!_activo || isClosed) return;
    final primera = state.posicion == null;
    emit(
      CompartirUbicacionEstado(
        posicion: posicion,
        compartidaEn: state.compartidaEn,
        error: state.error,
      ),
    );
    if (primera) unawaited(_compartir(posicion));
  }

  /// Deja de leer el GPS y de enviar posiciones. Se llama al salir del rol.
  Future<void> detener() async {
    _activo = false;
    _reloj?.cancel();
    _reloj = null;
    final suscripcion = _suscripcion;
    _suscripcion = null;
    await suscripcion?.cancel();
  }

  Future<void> _compartir(Posicion posicion) async {
    if (!_activo || isClosed) return;
    String? error;
    var compartidaEn = state.compartidaEn;
    try {
      await _repositorio.compartir(andinistaId, posicion);
      compartidaEn = DateTime.now();
    } catch (e) {
      error = mensajeDe(e);
    }
    if (isClosed) return;
    emit(
      CompartirUbicacionEstado(
        posicion: state.posicion,
        compartidaEn: compartidaEn,
        error: error,
      ),
    );
  }

  @override
  Future<void> close() async {
    await detener();
    return super.close();
  }
}
