import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/fallo.dart';
import '../../../core/red/stream_reconectable.dart';
import '../domain/posicion.dart';
import '../domain/ubicacion_repository.dart';
import 'gps_datasource.dart';

class UbicacionRepositoryImpl implements UbicacionRepository {
  UbicacionRepositoryImpl(this._gps, this._cliente);

  static const _tabla = 'posiciones';
  final GpsDatasource _gps;
  final SupabaseClient _cliente;
  Posicion? _ultima;

  @override
  Posicion? get ultimaConocida => _ultima;

  @override
  Stream<Posicion> observarGps() => _gps.posiciones().map((posicion) {
        _ultima = posicion;
        return posicion;
      });

  /// Hay una sola fila por andinista: siempre guarda la más reciente.
  @override
  Future<void> compartir(String andinistaId, Posicion posicion) async {
    try {
      await _cliente.from(_tabla).upsert({
        'andinista_id': andinistaId,
        'lat': posicion.latitud,
        'lng': posicion.longitud,
        'altitud': posicion.altitud,
        'registrado_en': posicion.registradaEn.toUtc().toIso8601String(),
      }).timeout(const Duration(seconds: 10));
    } catch (_) {
      throw const Fallo(
        'El refugio no está recibiendo tu posición. Revisa la conexión.',
      );
    }
  }

  @override
  Stream<Posicion?> observarCompartida(String andinistaId) =>
      streamReconectable(
        () => _cliente
            .from(_tabla)
            .stream(primaryKey: ['andinista_id'])
            .eq('andinista_id', andinistaId)
            .map((filas) => filas.isEmpty ? null : _desdeFila(filas.first)),
      );

  Posicion _desdeFila(Map<String, dynamic> fila) => Posicion(
        latitud: (fila['lat'] as num).toDouble(),
        longitud: (fila['lng'] as num).toDouble(),
        altitud: (fila['altitud'] as num?)?.toDouble(),
        registradaEn: DateTime.parse(fila['registrado_en'] as String).toLocal(),
      );
}
