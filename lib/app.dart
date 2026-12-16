import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/di/inyeccion.dart';
import 'core/tema/tema.dart';
import 'features/caida/domain/acelerometro_repository.dart';
import 'features/caida/domain/alerta_repository.dart';
import 'features/caida/domain/avisos_en_chat.dart';
import 'features/caida/domain/enviar_alerta.dart';
import 'features/caida/presentation/alerta_cubit.dart';
import 'features/caida/presentation/caida_bloc.dart';
import 'features/caida/presentation/simulador_cubit.dart';
import 'features/chat/domain/chat_repository.dart';
import 'features/chat/presentation/chat_cubit.dart';
import 'features/clima/domain/clima_repository.dart';
import 'features/clima/presentation/clima_cubit.dart';
import 'features/rol/domain/perfil.dart';
import 'features/rol/domain/perfil_repository.dart';
import 'features/rol/presentation/andinista_page.dart';
import 'features/rol/presentation/rescatista_page.dart';
import 'features/rol/presentation/rol_page.dart';
import 'features/ubicacion/domain/ubicacion_repository.dart';
import 'features/ubicacion/presentation/compartir_ubicacion_cubit.dart';
import 'features/ubicacion/presentation/seguir_andinista_cubit.dart';

class VigiaAndesApp extends StatelessWidget {
  const VigiaAndesApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'VigiaAndes',
        debugShowCheckedModeBanner: false,
        theme: crearTema(),
        home: RolPage(
          perfiles: sl<PerfilRepository>(),
          alElegir: _abrirSegunRol,
        ),
      );
}

void _abrirSegunRol(BuildContext context, Perfil perfil) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => switch (perfil.rol) {
        Rol.andinista => _ModoAndinista(perfil),
        Rol.rescatista => _ModoRescatista(perfil),
      },
    ),
  );
}

class _ModoAndinista extends StatelessWidget {
  const _ModoAndinista(this.perfil);

  final Perfil perfil;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => CompartirUbicacionCubit(
              sl<UbicacionRepository>(),
              andinistaId: perfil.id,
            ),
          ),
          BlocProvider(
            create: (_) => CaidaBloc(
              acelerometro: sl<AcelerometroRepository>(),
              enviarAlerta: sl<EnviarAlerta>(),
              avisos: sl<AvisosEnChat>(),
              andinistaId: perfil.id,
            ),
          ),
          BlocProvider(create: (_) => SimuladorCubit(sl<ControlSensor>())),
          BlocProvider(
            create: (_) => ChatCubit(sl<ChatRepository>(), autorId: perfil.id),
          ),
        ],
        child: AndinistaPage(
          perfil: perfil,
          rescatista: sl<PerfilRepository>().obtener(Rol.rescatista),
        ),
      );
}

class _ModoRescatista extends StatelessWidget {
  const _ModoRescatista(this.perfil);

  final Perfil perfil;

  @override
  Widget build(BuildContext context) {
    final andinista = sl<PerfilRepository>().obtener(Rol.andinista);
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => SeguirAndinistaCubit(
            sl<UbicacionRepository>(),
            andinistaId: andinista.id,
          ),
        ),
        BlocProvider(
          create: (_) => AlertaCubit(
            sl<AlertaRepository>(),
            andinistaId: andinista.id,
          ),
        ),
        BlocProvider(create: (_) => ClimaCubit(sl<ClimaRepository>())),
        BlocProvider(
          create: (_) => ChatCubit(sl<ChatRepository>(), autorId: perfil.id),
        ),
      ],
      child: RescatistaPage(andinista: andinista),
    );
  }
}
