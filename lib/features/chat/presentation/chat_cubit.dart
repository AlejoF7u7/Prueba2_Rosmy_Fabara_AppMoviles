import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/fallo.dart';
import '../domain/chat_repository.dart';
import '../domain/mensaje.dart';

class ChatEstado {
  const ChatEstado({this.mensajes, this.enviando = false, this.error});

  /// null mientras carga; lista vacía si nadie ha escrito.
  final List<Mensaje>? mensajes;
  final bool enviando;
  final String? error;
}

class ChatCubit extends Cubit<ChatEstado> {
  ChatCubit(this._repositorio, {required this.autorId})
      : super(const ChatEstado()) {
    _suscripcion = _repositorio.observar().listen(
          (mensajes) =>
              emit(ChatEstado(mensajes: mensajes, enviando: state.enviando)),
          onError: (Object _) => emit(
            ChatEstado(
              mensajes: state.mensajes,
              enviando: state.enviando,
              error: 'Sin conexión con el chat. Reconectando…',
            ),
          ),
        );
  }

  final ChatRepository _repositorio;
  final String autorId;
  late final StreamSubscription<List<Mensaje>> _suscripcion;

  /// Devuelve true si el mensaje salió, para que la pantalla limpie el campo.
  Future<bool> enviar(String texto) async {
    final limpio = texto.trim();
    if (limpio.isEmpty || state.enviando) return false;
    emit(ChatEstado(mensajes: state.mensajes, enviando: true));
    try {
      await _repositorio.enviar(autorId: autorId, texto: limpio);
      if (!isClosed) emit(ChatEstado(mensajes: state.mensajes));
      return true;
    } catch (error) {
      if (!isClosed) {
        emit(ChatEstado(mensajes: state.mensajes, error: mensajeDe(error)));
      }
      return false;
    }
  }

  @override
  Future<void> close() async {
    await _suscripcion.cancel();
    return super.close();
  }
}
