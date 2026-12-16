import 'mensaje.dart';

abstract interface class ChatRepository {
  /// Mensajes del más antiguo al más reciente, en tiempo real.
  Stream<List<Mensaje>> observar();

  Future<void> enviar({required String autorId, required String texto});
}
