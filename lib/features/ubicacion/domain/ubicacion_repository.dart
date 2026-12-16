import 'posicion.dart';

abstract interface class UbicacionRepository {
  /// Última posición leída del GPS en este teléfono.
  Posicion? get ultimaConocida;

  Stream<Posicion> observarGps();

  Future<void> compartir(String andinistaId, Posicion posicion);

  /// Posición que comparte el andinista, en tiempo real.
  Stream<Posicion?> observarCompartida(String andinistaId);
}
