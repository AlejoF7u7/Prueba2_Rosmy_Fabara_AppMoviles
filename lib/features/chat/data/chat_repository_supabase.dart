import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/fallo.dart';
import '../../../core/red/stream_reconectable.dart';
import '../domain/chat_repository.dart';
import '../domain/mensaje.dart';

class ChatRepositorySupabase implements ChatRepository {
  const ChatRepositorySupabase(this._cliente);

  static const _tabla = 'mensajes';
  final SupabaseClient _cliente;

  @override
  Stream<List<Mensaje>> observar() => streamReconectable(
        () => _cliente
            .from(_tabla)
            .stream(primaryKey: ['id'])
            // Trae los 100 últimos y luego los pone en orden de lectura.
            .order('creado_en')
            .limit(100)
            .map((filas) => filas.reversed.map(_desdeFila).toList()),
      );

  @override
  Future<void> enviar({required String autorId, required String texto}) async {
    try {
      await _cliente.from(_tabla).insert({
        'autor_id': autorId,
        'texto': texto,
      }).timeout(const Duration(seconds: 10));
    } catch (_) {
      throw const Fallo('El mensaje no se envió. Inténtalo otra vez.');
    }
  }

  Mensaje _desdeFila(Map<String, dynamic> fila) => Mensaje(
        autorId: fila['autor_id'] as String,
        texto: fila['texto'] as String,
        enviadoEn: DateTime.parse(fila['creado_en'] as String).toLocal(),
      );
}
