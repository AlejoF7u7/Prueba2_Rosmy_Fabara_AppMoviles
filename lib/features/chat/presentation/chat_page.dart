import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/tema/tema.dart';
import '../../../core/ui/aviso.dart';
import '../domain/mensaje.dart';
import 'chat_cubit.dart';

/// Misma pantalla para los dos roles: cambia quién es el autor.
class ChatPage extends StatefulWidget {
  const ChatPage({required this.nombreDelOtro, super.key});

  final String nombreDelOtro;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _campo = TextEditingController();

  @override
  void dispose() {
    _campo.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    final enviado = await context.read<ChatCubit>().enviar(_campo.text);
    // Si falla, el texto se queda en el campo para no volver a escribirlo.
    if (enviado && mounted) _campo.clear();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ChatCubit>();
    final estado = cubit.state;
    final mensajes = estado.mensajes;
    return Scaffold(
      appBar: AppBar(title: Text(widget.nombreDelOtro)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: switch (mensajes) {
                null => const Center(child: Text('Cargando mensajes…')),
                [] => const Center(
                    child: Text('Todavía no hay mensajes. Escribe el primero.'),
                  ),
                final lista => ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.all(16),
                    itemCount: lista.length,
                    itemBuilder: (context, i) {
                      final mensaje = lista[lista.length - 1 - i];
                      if (mensaje.esDelSistema) return _AvisoSistema(mensaje);
                      return _Burbuja(
                        mensaje,
                        propio: mensaje.autorId == cubit.autorId,
                      );
                    },
                  ),
              },
            ),
            if (estado.error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Aviso(estado.error!),
              ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _campo,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Escribe un mensaje',
                        filled: true,
                        fillColor: Paleta.nieve,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: estado.enviando ? null : _enviar,
                    child: const Text('Enviar'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Mensaje que escribe la app, no una persona: centrado, con borde y rótulo.
/// Si es una alerta, va en el color de rescate.
class _AvisoSistema extends StatelessWidget {
  const _AvisoSistema(this.mensaje);

  final Mensaje mensaje;

  @override
  Widget build(BuildContext context) {
    final hora = TimeOfDay.fromDateTime(mensaje.enviadoEn).format(context);
    final esAlerta = mensaje.texto.startsWith('ALERTA');
    final color = esAlerta ? Paleta.rescate : Paleta.roca;
    return Center(
      child: Container(
        key: const Key('mensaje-sistema'),
        constraints: const BoxConstraints(maxWidth: 340),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        decoration: BoxDecoration(
          color: Paleta.hielo,
          border: Border.all(color: color, width: 1.5),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  esAlerta ? Icons.warning_amber : Icons.info_outline,
                  size: 16,
                  color: color,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Mensaje del sistema · $hora',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              mensaje.texto,
              textAlign: TextAlign.center,
              style: TextStyle(color: color, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

class _Burbuja extends StatelessWidget {
  const _Burbuja(this.mensaje, {required this.propio});

  final Mensaje mensaje;
  final bool propio;

  @override
  Widget build(BuildContext context) {
    final hora = TimeOfDay.fromDateTime(mensaje.enviadoEn).format(context);
    return Align(
      alignment: propio ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        decoration: BoxDecoration(
          color: propio ? Paleta.laguna : Paleta.nieve,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              mensaje.texto,
              style: TextStyle(
                color: propio ? Paleta.nieve : Paleta.roca,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              hora,
              style: TextStyle(
                fontSize: 12,
                color: propio ? Paleta.hielo : Paleta.rocaClara,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
