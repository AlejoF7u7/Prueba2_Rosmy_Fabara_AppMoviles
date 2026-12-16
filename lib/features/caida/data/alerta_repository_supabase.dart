import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/fallo.dart';
import '../../../core/red/stream_reconectable.dart';
import '../../ubicacion/domain/posicion.dart';
import '../domain/alerta.dart';
import '../domain/alerta_repository.dart';

class AlertaRepositorySupabase implements AlertaRepository {
  const AlertaRepositorySupabase(this._cliente);

  static const _tabla = 'alertas';
  final SupabaseClient _cliente;

  @override
  Future<void> enviar(Alerta alerta) async {
    try {
      await _cliente.from(_tabla).upsert({
        'id': alerta.id,
        'andinista_id': alerta.andinistaId,
        'lat': alerta.posicion?.latitud,
        'lng': alerta.posicion?.longitud,
        'altitud': alerta.posicion?.altitud,
        'posicion_en': alerta.posicion?.registradaEn.toUtc().toIso8601String(),
        'estado': 'activa',
        'creado_en': alerta.detectadaEn.toUtc().toIso8601String(),
      }).timeout(const Duration(seconds: 10));
    } catch (_) {
      throw const Fallo('La alerta todavía no sale. No hay conexión.');
    }
  }

  @override
  Stream<Alerta?> observarPendiente(String andinistaId) => streamReconectable(
        () => _cliente
            .from(_tabla)
            .stream(primaryKey: ['id'])
            .eq('andinista_id', andinistaId)
            .order('creado_en')
            .limit(20)
            .map((filas) {
              final pendientes =
                  filas.where((fila) => fila['estado'] == 'activa');
              return pendientes.isEmpty ? null : _desdeFila(pendientes.first);
            }),
      );

  @override
  Future<void> marcarAtendida(String alertaId) async {
    try {
      await _cliente
          .from(_tabla)
          .update({'estado': 'atendida'}).eq('id', alertaId);
    } catch (_) {
      throw const Fallo('No se pudo marcar la alerta como atendida.');
    }
  }

  Alerta _desdeFila(Map<String, dynamic> fila) {
    final lat = fila['lat'] as num?;
    final lng = fila['lng'] as num?;
    final posicionEn = fila['posicion_en'] as String?;
    return Alerta(
      id: fila['id'] as String,
      andinistaId: fila['andinista_id'] as String,
      detectadaEn: DateTime.parse(fila['creado_en'] as String).toLocal(),
      atendida: fila['estado'] == 'atendida',
      posicion: lat == null || lng == null || posicionEn == null
          ? null
          : Posicion(
              latitud: lat.toDouble(),
              longitud: lng.toDouble(),
              altitud: (fila['altitud'] as num?)?.toDouble(),
              registradaEn: DateTime.parse(posicionEn).toLocal(),
            ),
    );
  }
}
