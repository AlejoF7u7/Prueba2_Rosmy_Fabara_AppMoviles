import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/tema/tema.dart';
import '../../../core/ui/aviso.dart';
import '../../../core/ui/boton_salir.dart';
import '../../../core/ui/hace_cuanto.dart';
import '../../caida/presentation/ajustes_sensor_page.dart';
import '../../caida/presentation/caida_bloc.dart';
import '../../caida/presentation/panel_lectura.dart';
import '../../caida/presentation/posible_caida_page.dart';
import '../../caida/presentation/simulador_cubit.dart';
import '../../chat/presentation/chat_cubit.dart';
import '../../chat/presentation/chat_page.dart';
import '../../ubicacion/presentation/compartir_ubicacion_cubit.dart';
import '../domain/perfil.dart';

class AndinistaPage extends StatelessWidget {
  const AndinistaPage({
    required this.perfil,
    required this.rescatista,
    super.key,
  });

  final Perfil perfil;
  final Perfil rescatista;

  void _abrirChat(BuildContext context) {
    final chat = context.read<ChatCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: chat,
          child: ChatPage(nombreDelOtro: rescatista.nombre),
        ),
      ),
    );
  }

  void _abrirAjustes(BuildContext context) {
    final caida = context.read<CaidaBloc>();
    final simulador = context.read<SimuladorCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: caida),
            BlocProvider.value(value: simulador),
          ],
          child: const AjustesSensorPage(),
        ),
      ),
    );
  }

  /// Se apila sobre lo que esté abierto: inicio, chat o ajustes.
  void _mostrarPosibleCaida(BuildContext context) {
    final caida = context.read<CaidaBloc>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => BlocProvider.value(
          value: caida,
          child: const PosibleCaidaPage(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => BlocListener<CaidaBloc, CaidaEstado>(
        listenWhen: (antes, ahora) =>
            antes.fase != ahora.fase && ahora.fase == FaseCaida.contando,
        listener: (context, _) => _mostrarPosibleCaida(context),
        child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: Text(perfil.nombre),
            actions: [
              IconButton(
                tooltip: 'Ajustes del sensor',
                onPressed: () => _abrirAjustes(context),
                icon: const Icon(Icons.tune),
              ),
              BotonSalir(
                antesDeSalir: context.read<CompartirUbicacionCubit>().detener,
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const _MiPosicion(),
              const Divider(height: 48),
              const Text('Acelerómetro', style: Rotulos.titulo),
              const SizedBox(height: 4),
              const Text(
                'Si detecta una posible caída, te pregunta antes de avisar.',
                style: Rotulos.detalle,
              ),
              const SizedBox(height: 16),
              BlocBuilder<CaidaBloc, CaidaEstado>(
                builder: (context, estado) => Column(
                  children: [
                    PanelLectura(estado.lectura),
                    if (estado.error != null) Aviso(estado.error!),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(76),
                  textStyle: Rotulos.titulo,
                ),
                onPressed: () => _abrirChat(context),
                child: const Text('Escribir al refugio'),
              ),
            ),
          ),
        ),
      );
}

class _MiPosicion extends StatelessWidget {
  const _MiPosicion();

  @override
  Widget build(BuildContext context) {
    final estado = context.watch<CompartirUbicacionCubit>().state;
    final posicion = estado.posicion;
    final altitud = posicion?.altitud;
    final compartidaEn = estado.compartidaEn;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Tu posición', style: Rotulos.titulo),
        const SizedBox(height: 8),
        if (posicion == null && estado.error == null)
          const Text('Buscando señal de GPS…'),
        if (posicion != null) ...[
          if (altitud != null)
            Text(
              '${altitud.round()} m',
              style: Rotulos.cifra.copyWith(fontSize: 56),
            ),
          Text(
            '${posicion.latitud.toStringAsFixed(5)}, '
            '${posicion.longitud.toStringAsFixed(5)}',
            style: const TextStyle(fontSize: 18),
          ),
        ],
        if (compartidaEn != null)
          HaceCuanto(
            compartidaEn,
            prefijo: 'Compartida con el refugio ',
            estilo: Rotulos.detalle,
          ),
        if (estado.error != null) ...[
          const SizedBox(height: 10),
          Aviso(
            estado.error!,
            alReintentar: context.read<CompartirUbicacionCubit>().iniciar,
          ),
        ],
      ],
    );
  }
}
