import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/tema/tema.dart';
import '../domain/lectura_acelerometro.dart';
import 'caida_bloc.dart';
import 'panel_lectura.dart';
import 'simulador_cubit.dart';

/// Aquí, y solo aquí, se cambia entre el sensor real y el simulador.
class AjustesSensorPage extends StatelessWidget {
  const AjustesSensorPage({super.key});

  @override
  Widget build(BuildContext context) {
    final simulador = context.watch<SimuladorCubit>();
    final estado = simulador.state;
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes del sensor')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          BlocBuilder<CaidaBloc, CaidaEstado>(
            builder: (context, caida) => PanelLectura(caida.lectura),
          ),
          const SizedBox(height: 28),
          SegmentedButton<OrigenLectura>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: OrigenLectura.real,
                label: Text('Sensor real'),
              ),
              ButtonSegment(
                value: OrigenLectura.simulada,
                label: Text('Simulador'),
              ),
            ],
            selected: {estado.origen},
            onSelectionChanged: (seleccion) => simulador.usar(seleccion.first),
          ),
          const SizedBox(height: 28),
          Text(
            'Lectura simulada: '
            '${estado.valor.toStringAsFixed(1).replaceAll('.', ',')} m/s²',
          ),
          Slider(
            value: estado.valor,
            max: 40,
            onChanged: estado.activo ? simulador.moverDeslizante : null,
          ),
          const Text(
            '0 es caída libre, 9,8 es el teléfono quieto y más de 25 es un '
            'golpe fuerte.',
            style: Rotulos.detalle,
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: estado.activo ? simulador.simularCaida : null,
            child: const Text('Simular caída'),
          ),
          if (!estado.activo) ...[
            const SizedBox(height: 8),
            const Text(
              'Elige Simulador para usar el deslizante y el botón.',
              style: Rotulos.detalle,
            ),
          ],
        ],
      ),
    );
  }
}
