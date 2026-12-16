import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/tema/tema.dart';
import 'caida_bloc.dart';

/// Se abre sobre cualquier pantalla del andinista mientras hay una posible
/// caída y se cierra sola cuando vuelve la vigilancia.
class PosibleCaidaPage extends StatelessWidget {
  const PosibleCaidaPage({super.key});

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        child: BlocConsumer<CaidaBloc, CaidaEstado>(
          listenWhen: (antes, ahora) =>
              antes.fase != ahora.fase && ahora.fase == FaseCaida.vigilando,
          listener: (context, _) => Navigator.of(context).pop(),
          buildWhen: (antes, ahora) =>
              ahora.fase != FaseCaida.vigilando &&
              (antes.fase != ahora.fase ||
                  antes.segundosRestantes != ahora.segundosRestantes ||
                  antes.error != ahora.error),
          builder: (context, estado) => Scaffold(
            backgroundColor: Paleta.rescate,
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: switch (estado.fase) {
                  FaseCaida.enviada => const _Enviada(),
                  FaseCaida.enviando => _Enviando(error: estado.error),
                  _ => _Cuenta(segundos: estado.segundosRestantes),
                },
              ),
            ),
          ),
        ),
      );
}

const _textoClaro = TextStyle(color: Paleta.nieve, fontSize: 18);

class _Cuenta extends StatelessWidget {
  const _Cuenta({required this.segundos});

  final int segundos;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '¿Estás bien?',
            style: Rotulos.titulo.copyWith(color: Paleta.nieve, fontSize: 40),
          ),
          const SizedBox(height: 8),
          const Text(
            'Parece que hubo una caída. Si no respondes, avisaremos al '
            'refugio.',
            style: _textoClaro,
          ),
          Expanded(
            child: FittedBox(
              child: Text(
                '$segundos',
                style: Rotulos.cifra.copyWith(
                  color: Paleta.nieve,
                  fontSize: 220,
                ),
              ),
            ),
          ),
          // Botón enorme para acertar con guantes.
          SizedBox(
            height: 160,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Paleta.nieve,
                foregroundColor: Paleta.roca,
                textStyle: Rotulos.titulo.copyWith(fontSize: 40),
              ),
              onPressed: () =>
                  context.read<CaidaBloc>().add(const EstoyBienPulsado()),
              child: const Text('Estoy bien'),
            ),
          ),
        ],
      );
}

class _Enviando extends StatelessWidget {
  const _Enviando({this.error});

  final String? error;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Avisando al refugio',
            style: Rotulos.titulo.copyWith(color: Paleta.nieve, fontSize: 40),
          ),
          const SizedBox(height: 16),
          const LinearProgressIndicator(
            color: Paleta.nieve,
            backgroundColor: Colors.transparent,
          ),
          const SizedBox(height: 16),
          if (error != null)
            Text('$error Seguimos intentando.', style: _textoClaro),
        ],
      );
}

class _Enviada extends StatelessWidget {
  const _Enviada();

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Spacer(),
          Text(
            'Tu alerta ya salió hacia el refugio',
            style: Rotulos.titulo.copyWith(color: Paleta.nieve, fontSize: 40),
          ),
          const SizedBox(height: 8),
          const Text(
            'Si puedes, quédate donde estás y escribe por el chat.',
            style: _textoClaro,
          ),
          const Spacer(),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: Paleta.nieve,
              side: const BorderSide(color: Paleta.nieve),
            ),
            onPressed: () =>
                context.read<CaidaBloc>().add(const VigilanciaReanudada()),
            child: const Text('Volver a la app'),
          ),
        ],
      );
}
