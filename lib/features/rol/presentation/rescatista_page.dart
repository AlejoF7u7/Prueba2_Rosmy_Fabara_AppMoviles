import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/tema/tema.dart';
import '../../../core/ui/aviso.dart';
import '../../../core/ui/boton_salir.dart';
import '../../../core/ui/hace_cuanto.dart';
import '../../caida/domain/alerta.dart';
import '../../caida/presentation/alerta_cubit.dart';
import '../../chat/presentation/chat_cubit.dart';
import '../../chat/presentation/chat_page.dart';
import '../../clima/presentation/clima_cubit.dart';
import '../../clima/presentation/panel_clima.dart';
import '../../ubicacion/presentation/mapa_andinista.dart';
import '../../ubicacion/presentation/seguir_andinista_cubit.dart';
import '../domain/perfil.dart';

class RescatistaPage extends StatelessWidget {
  const RescatistaPage({
    required this.andinista,
    super.key,
  });

  final Perfil andinista;

  void _abrirChat(BuildContext context) {
    final chat = context.read<ChatCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: chat,
          child: ChatPage(nombreDelOtro: andinista.nombre),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final seguimiento = context.watch<SeguirAndinistaCubit>().state;
    final alertas = context.watch<AlertaCubit>().state;
    final alerta = alertas.pendiente;
    return BlocListener<SeguirAndinistaCubit, SeguirAndinistaEstado>(
      // El clima se pide solo con la primera posición. Después, con el botón.
      listenWhen: (antes, ahora) =>
          antes.posicion == null && ahora.posicion != null,
      listener: (context, estado) =>
          context.read<ClimaCubit>().consultar(estado.posicion!),
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text('Guardia del refugio'),
          actions: const [BotonSalir()],
        ),
        body: Column(
          children: [
            if (alerta != null) _BandaAlerta(alerta, andinista.nombre),
            if (alertas.error != null) Aviso(alertas.error!),
            Expanded(
              flex: 5,
              child: MapaAndinista(
                posicion: seguimiento.posicion,
                enAlerta: alerta != null,
              ),
            ),
            Expanded(
              flex: 4,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                children: [
                  _Ficha(andinista.nombre, seguimiento),
                  if (seguimiento.posicion != null) ...[
                    const Divider(height: 28),
                    PanelClima(posicion: seguimiento.posicion!),
                  ],
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: FilledButton(
              onPressed: () => _abrirChat(context),
              child: Text('Escribir a ${andinista.nombre}'),
            ),
          ),
        ),
      ),
    );
  }
}

class _Ficha extends StatelessWidget {
  const _Ficha(this.nombre, this.estado);

  final String nombre;
  final SeguirAndinistaEstado estado;

  @override
  Widget build(BuildContext context) {
    final posicion = estado.posicion;
    final altitud = posicion?.altitud;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(nombre, style: Rotulos.titulo)),
            if (altitud != null)
              Text(
                '${altitud.round()} m',
                style: Rotulos.cifra.copyWith(fontSize: 28),
              ),
          ],
        ),
        if (posicion == null)
          const Text('Todavía no comparte su posición.')
        else ...[
          HaceCuanto(posicion.registradaEn, prefijo: 'Última posición '),
          Text(
            '${posicion.latitud.toStringAsFixed(5)}, '
            '${posicion.longitud.toStringAsFixed(5)}',
            style: Rotulos.detalle,
          ),
        ],
        if (estado.error != null) ...[
          const SizedBox(height: 8),
          Aviso(estado.error!),
        ],
      ],
    );
  }
}

class _BandaAlerta extends StatelessWidget {
  const _BandaAlerta(this.alerta, this.nombre);

  final Alerta alerta;
  final String nombre;

  @override
  Widget build(BuildContext context) {
    final posicion = alerta.posicion;
    const claro = TextStyle(color: Paleta.nieve);
    return Container(
      width: double.infinity,
      color: Paleta.rescate,
      padding: const EdgeInsets.fromLTRB(20, 14, 12, 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Posible caída de $nombre',
                  style: Rotulos.titulo.copyWith(color: Paleta.nieve),
                ),
                HaceCuanto(
                  alerta.detectadaEn,
                  prefijo: 'No respondió. Ocurrió ',
                  estilo: claro,
                ),
                Text(
                  posicion == null
                      ? 'La alerta llegó sin posición.'
                      : '${posicion.latitud.toStringAsFixed(5)}, '
                          '${posicion.longitud.toStringAsFixed(5)}',
                  style: claro,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Paleta.nieve,
              foregroundColor: Paleta.roca,
            ),
            onPressed: context.read<AlertaCubit>().atender,
            child: const Text('Atender'),
          ),
        ],
      ),
    );
  }
}
