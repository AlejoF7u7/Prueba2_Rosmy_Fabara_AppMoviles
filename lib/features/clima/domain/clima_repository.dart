import '../../ubicacion/domain/posicion.dart';
import 'clima.dart';

abstract interface class ClimaRepository {
  Future<Clima> consultar(Posicion posicion);
}
