import 'alerta.dart';

abstract interface class AlertaRepository {
  /// Se puede repetir con la misma alerta sin duplicarla.
  Future<void> enviar(Alerta alerta);

  /// Última alerta sin atender, o null si no hay.
  Stream<Alerta?> observarPendiente(String andinistaId);

  Future<void> marcarAtendida(String alertaId);
}
