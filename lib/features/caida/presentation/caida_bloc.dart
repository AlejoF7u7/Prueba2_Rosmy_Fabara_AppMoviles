import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/fallo.dart';
import '../domain/acelerometro_repository.dart';
import '../domain/avisos_en_chat.dart';
import '../domain/detector_caida.dart';
import '../domain/enviar_alerta.dart';
import '../domain/lectura_acelerometro.dart';

// Eventos -------------------------------------------------------------------

sealed class CaidaEvento {
  const CaidaEvento();
}

final class LecturaRecibida extends CaidaEvento {
  const LecturaRecibida(this.lectura);
  final LecturaAcelerometro lectura;
}

final class SensorFallo extends CaidaEvento {
  const SensorFallo(this.mensaje);
  final String mensaje;
}

final class SegundoTranscurrido extends CaidaEvento {
  const SegundoTranscurrido();
}

final class EstoyBienPulsado extends CaidaEvento {
  const EstoyBienPulsado();
}

final class EnvioSolicitado extends CaidaEvento {
  const EnvioSolicitado();
}

final class VigilanciaReanudada extends CaidaEvento {
  const VigilanciaReanudada();
}

// Estado --------------------------------------------------------------------

enum FaseCaida { vigilando, contando, enviando, enviada }

class CaidaEstado {
  const CaidaEstado({
    this.fase = FaseCaida.vigilando,
    this.segundosRestantes = 0,
    this.lectura,
    this.error,
  });

  final FaseCaida fase;
  final int segundosRestantes;
  final LecturaAcelerometro? lectura;
  final String? error;
}

// Bloc ----------------------------------------------------------------------

class CaidaBloc extends Bloc<CaidaEvento, CaidaEstado> {
  CaidaBloc({
    required AcelerometroRepository acelerometro,
    required EnviarAlerta enviarAlerta,
    required this.andinistaId,
    AvisosEnChat? avisos,
    DetectorCaida? detector,
    this.segundosParaResponder = 20,
    this.esperaReintento = const Duration(seconds: 5),
  })  : _enviarAlerta = enviarAlerta,
        _avisos = avisos,
        _detector = detector ?? DetectorCaida(),
        super(const CaidaEstado()) {
    on<LecturaRecibida>(_alRecibirLectura);
    on<SensorFallo>(_alFallarSensor);
    on<SegundoTranscurrido>(_alPasarSegundo);
    on<EstoyBienPulsado>(_alEstarBien);
    on<EnvioSolicitado>(_alEnviar);
    on<VigilanciaReanudada>(_alReanudar);

    _lecturas = acelerometro.observar().listen(
          (lectura) => add(LecturaRecibida(lectura)),
          onError: (Object error) => add(SensorFallo(mensajeDe(error))),
        );
  }

  final String andinistaId;
  final int segundosParaResponder;
  final Duration esperaReintento;
  final EnviarAlerta _enviarAlerta;
  final AvisosEnChat? _avisos;
  final DetectorCaida _detector;

  /// Intentos para dejar un mensaje del sistema en el chat.
  static const _intentosChat = 5;

  /// El detector revisa todas las lecturas, pero la pantalla se refresca como
  /// máximo 20 veces por segundo.
  static const _refresco = Duration(milliseconds: 50);

  late final StreamSubscription<LecturaAcelerometro> _lecturas;
  Timer? _cuentaRegresiva;
  Timer? _reintento;
  DateTime? _detectadaEn;

  void _alRecibirLectura(LecturaRecibida evento, Emitter<CaidaEstado> emit) {
    final lectura = evento.lectura;

    if (state.fase == FaseCaida.vigilando && _detector.procesar(lectura)) {
      _detectadaEn = lectura.instante;
      _cuentaRegresiva = Timer.periodic(
        const Duration(seconds: 1),
        (_) => add(const SegundoTranscurrido()),
      );
      emit(
        CaidaEstado(
          fase: FaseCaida.contando,
          segundosRestantes: segundosParaResponder,
          lectura: lectura,
        ),
      );
      return;
    }

    final anterior = state.lectura;
    final tocaRefrescar = anterior == null ||
        anterior.origen != lectura.origen ||
        lectura.instante.difference(anterior.instante).abs() >= _refresco;
    if (tocaRefrescar) {
      emit(
        CaidaEstado(
          fase: state.fase,
          segundosRestantes: state.segundosRestantes,
          lectura: lectura,
          // Si hay lecturas, un error previo del sensor ya no aplica.
          error: state.fase == FaseCaida.vigilando ? null : state.error,
        ),
      );
    }
  }

  void _alFallarSensor(SensorFallo evento, Emitter<CaidaEstado> emit) {
    if (state.fase != FaseCaida.vigilando) return;
    emit(CaidaEstado(error: evento.mensaje));
  }

  void _alPasarSegundo(SegundoTranscurrido evento, Emitter<CaidaEstado> emit) {
    if (state.fase != FaseCaida.contando) return;
    final restantes = state.segundosRestantes - 1;
    if (restantes <= 0) {
      // Sin respuesta: se trata como emergencia.
      _cuentaRegresiva?.cancel();
      add(const EnvioSolicitado());
    }
    emit(
      CaidaEstado(
        fase: FaseCaida.contando,
        segundosRestantes: restantes < 0 ? 0 : restantes,
        lectura: state.lectura,
      ),
    );
  }

  void _alEstarBien(EstoyBienPulsado evento, Emitter<CaidaEstado> emit) {
    if (state.fase != FaseCaida.contando) return;
    _volverAVigilar(emit);
    final avisos = _avisos;
    if (avisos != null) unawaited(_publicarEnChat(avisos.andinistaEstaBien));
  }

  /// El mensaje del chat va aparte de la alerta: si falla, la alerta ya está
  /// guardada y no se repite. Se reintenta unas veces y luego se deja.
  Future<void> _publicarEnChat(Future<void> Function() publicar) async {
    for (var intento = 1; intento <= _intentosChat; intento++) {
      try {
        await publicar();
        return;
      } catch (_) {
        if (isClosed || intento == _intentosChat) return;
        await Future<void>.delayed(esperaReintento);
      }
    }
  }

  Future<void> _alEnviar(
    EnvioSolicitado evento,
    Emitter<CaidaEstado> emit,
  ) async {
    final detectadaEn = _detectadaEn;
    if (detectadaEn == null || state.fase == FaseCaida.enviada) return;
    _reintento?.cancel();
    emit(CaidaEstado(fase: FaseCaida.enviando, lectura: state.lectura));
    try {
      final alerta = await _enviarAlerta(
        andinistaId: andinistaId,
        detectadaEn: detectadaEn,
      );
      emit(CaidaEstado(fase: FaseCaida.enviada, lectura: state.lectura));
      final avisos = _avisos;
      if (avisos != null) {
        unawaited(
          _publicarEnChat(() => avisos.alertaEnviada(alerta.posicion)),
        );
      }
    } catch (error) {
      emit(
        CaidaEstado(
          fase: FaseCaida.enviando,
          lectura: state.lectura,
          error: mensajeDe(error),
        ),
      );
      // La alerta no se abandona: se insiste hasta que salga.
      if (!isClosed) {
        _reintento = Timer(esperaReintento, () => add(const EnvioSolicitado()));
      }
    }
  }

  void _alReanudar(VigilanciaReanudada evento, Emitter<CaidaEstado> emit) {
    if (state.fase == FaseCaida.enviada) _volverAVigilar(emit);
  }

  void _volverAVigilar(Emitter<CaidaEstado> emit) {
    _cuentaRegresiva?.cancel();
    _detectadaEn = null;
    _detector.reiniciar();
    emit(CaidaEstado(lectura: state.lectura));
  }

  @override
  Future<void> close() async {
    _cuentaRegresiva?.cancel();
    _reintento?.cancel();
    await _lecturas.cancel();
    return super.close();
  }
}
