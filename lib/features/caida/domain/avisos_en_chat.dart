import '../../chat/domain/chat_repository.dart';
import '../../chat/domain/mensaje.dart';
import '../../ubicacion/domain/posicion.dart';

/// Mensajes del sistema que deja la detección de caídas en el chat, para que
/// los dos vean qué pasó.
class AvisosEnChat {
  const AvisosEnChat(this._chat);

  final ChatRepository _chat;

  static const textoEstaBien =
      'El andinista está bien: respondió "Estoy bien" a la posible caída. '
      'No se envió alerta al refugio.';

  static String textoAlerta(Posicion? posicion) =>
      'ALERTA: posible caída del andinista. No respondió a la cuenta '
      'regresiva. ${posicion == null ? 'Todavía no había una posición '
          'conocida.' : 'Última posición: '
          '${posicion.latitud.toStringAsFixed(5)}, '
          '${posicion.longitud.toStringAsFixed(5)}.'}';

  Future<void> andinistaEstaBien() =>
      _chat.enviar(autorId: Mensaje.sistema, texto: textoEstaBien);

  Future<void> alertaEnviada(Posicion? posicion) =>
      _chat.enviar(autorId: Mensaje.sistema, texto: textoAlerta(posicion));
}
