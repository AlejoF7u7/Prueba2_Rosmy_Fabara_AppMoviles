import 'package:vigiaandes/core/error/fallo.dart';
import 'package:vigiaandes/features/caida/data/acelerometro_repository_impl.dart';
import 'package:vigiaandes/features/caida/data/fuente_acelerometro.dart';
import 'package:vigiaandes/features/caida/data/fuente_simulada.dart';
import 'package:vigiaandes/features/caida/domain/alerta.dart';
import 'package:vigiaandes/features/caida/domain/alerta_repository.dart';
import 'package:vigiaandes/features/caida/domain/avisos_en_chat.dart';
import 'package:vigiaandes/features/chat/domain/chat_repository.dart';
import 'package:vigiaandes/features/chat/domain/mensaje.dart';
import 'package:vigiaandes/features/caida/domain/enviar_alerta.dart';
import 'package:vigiaandes/features/caida/domain/lectura_acelerometro.dart';
import 'package:vigiaandes/features/caida/presentation/caida_bloc.dart';
import 'package:vigiaandes/features/ubicacion/domain/posicion.dart';
import 'package:vigiaandes/features/ubicacion/domain/ubicacion_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class _SensorQuieto implements FuenteAcelerometro {
  @override
  Stream<LecturaAcelerometro> lecturas() => Stream.periodic(
        const Duration(milliseconds: 20),
        (_) => LecturaAcelerometro(
          x: 0,
          y: 9.8,
          z: 0,
          instante: DateTime.now(),
          origen: OrigenLectura.real,
        ),
      );
}

class _AlertasFalsas implements AlertaRepository {
  final enviadas = <Alerta>[];
  int fallosPendientes = 0;

  @override
  Future<void> enviar(Alerta alerta) async {
    if (fallosPendientes > 0) {
      fallosPendientes--;
      throw const Fallo('sin conexión');
    }
    enviadas.add(alerta);
  }

  @override
  Future<void> marcarAtendida(String alertaId) async {}

  @override
  Stream<Alerta?> observarPendiente(String andinistaId) =>
      const Stream.empty();
}

class _ChatFalso implements ChatRepository {
  final enviados = <({String autorId, String texto})>[];

  @override
  Future<void> enviar({required String autorId, required String texto}) async =>
      enviados.add((autorId: autorId, texto: texto));

  @override
  Stream<List<Mensaje>> observar() => const Stream.empty();
}

class _UbicacionFalsa implements UbicacionRepository {
  @override
  Posicion? get ultimaConocida => Posicion(
        latitud: -0.68,
        longitud: -78.43,
        altitud: 4864,
        registradaEn: DateTime(2026),
      );

  @override
  Future<void> compartir(String andinistaId, Posicion posicion) async {}

  @override
  Stream<Posicion?> observarCompartida(String andinistaId) =>
      const Stream.empty();

  @override
  Stream<Posicion> observarGps() => const Stream.empty();
}

void main() {
  late AcelerometroRepositoryImpl acelerometro;
  late _AlertasFalsas alertas;
  late _ChatFalso chat;
  late CaidaBloc bloc;

  setUp(() {
    acelerometro = AcelerometroRepositoryImpl(
      real: _SensorQuieto(),
      simulada: FuenteSimulada(),
    );
    alertas = _AlertasFalsas();
    chat = _ChatFalso();
    bloc = CaidaBloc(
      acelerometro: acelerometro,
      enviarAlerta: EnviarAlerta(alertas, _UbicacionFalsa()),
      avisos: AvisosEnChat(chat),
      andinistaId: 'andinista-1',
      segundosParaResponder: 2,
      esperaReintento: const Duration(milliseconds: 100),
    );
  });

  tearDown(() => bloc.close());

  Future<void> esperarFase(FaseCaida fase) => bloc.stream
      .firstWhere((estado) => estado.fase == fase)
      .timeout(const Duration(seconds: 8));

  Future<void> simularCaida() async {
    acelerometro.usar(OrigenLectura.simulada);
    final contando = esperarFase(FaseCaida.contando);
    acelerometro.simularCaida();
    await contando;
  }

  test('cada lectura dice si es real o simulada', () async {
    final real = await bloc.stream.firstWhere((e) => e.lectura != null);
    expect(real.lectura!.origen, OrigenLectura.real);

    acelerometro.usar(OrigenLectura.simulada);
    await bloc.stream
        .firstWhere((e) => e.lectura?.origen == OrigenLectura.simulada)
        .timeout(const Duration(seconds: 2));
  });

  test('"Estoy bien" cancela y no se avisa a nadie', () async {
    await simularCaida();
    final vigilando = esperarFase(FaseCaida.vigilando);
    bloc.add(const EstoyBienPulsado());
    await vigilando;
    await Future<void>.delayed(const Duration(milliseconds: 2500));
    expect(alertas.enviadas, isEmpty);
    // 2.3: en el chat queda un mensaje del sistema que dice que está bien.
    expect(chat.enviados, hasLength(1));
    expect(chat.enviados.single.autorId, Mensaje.sistema);
    expect(chat.enviados.single.texto, contains('está bien'));
  });

  test('sin respuesta se envía una alerta con la última posición', () async {
    await simularCaida();
    await esperarFase(FaseCaida.enviada);
    expect(alertas.enviadas, hasLength(1));
    expect(alertas.enviadas.single.posicion!.altitud, 4864);
    // 2.4: en el chat queda un mensaje del sistema con la alerta.
    await pumpEventQueue();
    expect(chat.enviados, hasLength(1));
    expect(chat.enviados.single.autorId, Mensaje.sistema);
    expect(chat.enviados.single.texto, startsWith('ALERTA'));
    expect(chat.enviados.single.texto, contains('-0.68000, -78.43000'));
  });

  test('la cuenta regresiva dura 20 segundos', () {
    final porDefecto = CaidaBloc(
      acelerometro: acelerometro,
      enviarAlerta: EnviarAlerta(alertas, _UbicacionFalsa()),
      andinistaId: 'andinista-1',
    );
    expect(porDefecto.segundosParaResponder, 20);
    addTearDown(porDefecto.close);
  });

  test('si falla el envío, insiste hasta que sale', () async {
    alertas.fallosPendientes = 2;
    await simularCaida();
    await esperarFase(FaseCaida.enviada);
    expect(alertas.enviadas, hasLength(1));
  });
}
