import '../../ubicacion/domain/ubicacion_repository.dart';
import 'alerta.dart';
import 'alerta_repository.dart';

/// Caso de uso: avisa al rescatista con la última posición conocida.
class EnviarAlerta {
  const EnviarAlerta(this._alertas, this._ubicacion);

  final AlertaRepository _alertas;
  final UbicacionRepository _ubicacion;

  /// Guarda la alerta y la devuelve tal como quedó guardada.
  Future<Alerta> call({
    required String andinistaId,
    required DateTime detectadaEn,
  }) async {
    final alerta = Alerta(
      // El id sale del momento de la caída: reintentar no crea otra alerta.
      id: '$andinistaId-${detectadaEn.millisecondsSinceEpoch}',
      andinistaId: andinistaId,
      detectadaEn: detectadaEn,
      posicion: _ubicacion.ultimaConocida,
    );
    await _alertas.enviar(alerta);
    return alerta;
  }
}
