import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/caida/data/acelerometro_repository_impl.dart';
import '../../features/caida/data/alerta_repository_supabase.dart';
import '../../features/caida/data/fuente_real.dart';
import '../../features/caida/data/fuente_simulada.dart';
import '../../features/caida/domain/acelerometro_repository.dart';
import '../../features/caida/domain/alerta_repository.dart';
import '../../features/caida/domain/avisos_en_chat.dart';
import '../../features/caida/domain/enviar_alerta.dart';
import '../../features/chat/data/chat_repository_supabase.dart';
import '../../features/chat/domain/chat_repository.dart';
import '../../features/clima/data/clima_repository_open_meteo.dart';
import '../../features/clima/domain/clima_repository.dart';
import '../../features/rol/data/perfil_repository_quemado.dart';
import '../../features/rol/domain/perfil_repository.dart';
import '../../features/ubicacion/data/gps_datasource.dart';
import '../../features/ubicacion/data/ubicacion_repository_impl.dart';
import '../../features/ubicacion/domain/ubicacion_repository.dart';

final sl = GetIt.instance;

/// Único lugar donde cada contrato se une con su implementación.
void configurarDependencias(SupabaseClient supabase) {
  // Una sola instancia con dos contratos: la pantalla principal recibe
  // AcelerometroRepository y "Ajustes del sensor" recibe ControlSensor.
  final acelerometro = AcelerometroRepositoryImpl(
    real: FuenteReal(),
    simulada: FuenteSimulada(),
  );
  sl
    ..registerSingleton<AcelerometroRepository>(acelerometro)
    ..registerSingleton<ControlSensor>(acelerometro)
    ..registerLazySingleton<PerfilRepository>(
      () => const PerfilRepositoryQuemado(),
    )
    ..registerLazySingleton<UbicacionRepository>(
      () => UbicacionRepositoryImpl(const GpsDatasource(), supabase),
    )
    ..registerLazySingleton<AlertaRepository>(
      () => AlertaRepositorySupabase(supabase),
    )
    ..registerLazySingleton<ChatRepository>(
      () => ChatRepositorySupabase(supabase),
    )
    ..registerLazySingleton<ClimaRepository>(
      () => ClimaRepositoryOpenMeteo(http.Client()),
    )
    ..registerLazySingleton(
      () => EnviarAlerta(sl<AlertaRepository>(), sl<UbicacionRepository>()),
    )
    ..registerLazySingleton(() => AvisosEnChat(sl<ChatRepository>()));
}
