import '../domain/lectura_acelerometro.dart';

abstract interface class FuenteAcelerometro {
  Stream<LecturaAcelerometro> lecturas();
}
