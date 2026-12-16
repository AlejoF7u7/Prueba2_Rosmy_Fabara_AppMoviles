import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/tema/tema.dart';
import '../../../core/ui/aviso.dart';
import '../../../core/ui/hace_cuanto.dart';
import '../../ubicacion/domain/posicion.dart';
import 'clima_cubit.dart';

class PanelClima extends StatelessWidget {
  const PanelClima({required this.posicion, super.key});

  final Posicion posicion;

  /// Texto fijo cuando la consulta falla, sea cual sea la causa.
  static const textoError = 'No se pudo obtener el clima';

  @override
  Widget build(BuildContext context) {
    final estado = context.watch<ClimaCubit>().state;
    final clima = estado.clima;
    void consultar() => context.read<ClimaCubit>().consultar(posicion);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Clima en ese punto', style: Rotulos.detalle),
            ),
            if (clima != null)
              HaceCuanto(clima.consultadoEn, estilo: Rotulos.detalle),
            IconButton(
              tooltip: 'Actualizar clima',
              onPressed: estado.cargando ? null : consultar,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        if (clima != null) ...[
          Wrap(
            spacing: 28,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              Text(
                '${clima.temperatura.round()} °C',
                style: Rotulos.cifra.copyWith(fontSize: 44),
              ),
              _Dato('Sensación', '${clima.sensacion.round()} °C'),
              _Dato('Viento', '${clima.viento.round()} km/h'),
              _Dato('Ráfagas', '${clima.rafagas.round()} km/h'),
            ],
          ),
          const SizedBox(height: 6),
          Text(clima.descripcion),
        ] else if (estado.cargando)
          const Text('Consultando…'),
        if (estado.error != null) ...[
          const SizedBox(height: 10),
          Aviso(
            PanelClima.textoError,
            key: const Key('clima-error'),
            alReintentar: consultar,
          ),
        ],
      ],
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato(this.rotulo, this.valor);

  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(rotulo, style: Rotulos.detalle),
          Text(valor, style: Rotulos.cifra.copyWith(fontSize: 22)),
        ],
      );
}
