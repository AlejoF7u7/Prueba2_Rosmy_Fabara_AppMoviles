import 'package:vigiaandes/features/caida/domain/detector_caida.dart';
import 'package:vigiaandes/features/caida/domain/lectura_acelerometro.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pasa por el detector tramos de (duración en ms, valor) cada 20 ms y cuenta
/// cuántas caídas reconoce.
int caidasEn(List<(int, double)> tramos) {
  final detector = DetectorCaida();
  var instante = DateTime(2026);
  var caidas = 0;
  for (final (duracion, valor) in tramos) {
    for (var ms = 0; ms < duracion; ms += 20) {
      final lectura = LecturaAcelerometro(
        x: 0,
        y: 0,
        z: valor,
        instante: instante,
        origen: OrigenLectura.real,
      );
      if (detector.procesar(lectura)) caidas++;
      instante = instante.add(const Duration(milliseconds: 20));
    }
  }
  return caidas;
}

void main() {
  test('la magnitud no depende de la orientación', () {
    LecturaAcelerometro lectura(double x, double y, double z) =>
        LecturaAcelerometro(
          x: x,
          y: y,
          z: z,
          instante: DateTime(2026),
          origen: OrigenLectura.real,
        );
    expect(lectura(0, 0, 9.8).magnitud, closeTo(9.8, 0.001));
    expect(lectura(-9.8, 0, 0).magnitud, closeTo(9.8, 0.001));
    expect(lectura(3, 4, 0).magnitud, closeTo(5, 0.001));
  });

  test('aire y golpe seguido es una caída', () {
    expect(caidasEn([(400, 9.8), (400, 0.4), (120, 32), (400, 9.8)]), 1);
  });

  test('el teléfono quieto no es una caída', () {
    expect(caidasEn([(5000, 9.8)]), 0);
  });

  test('un golpe sin tramo en el aire no es una caída', () {
    expect(caidasEn([(400, 9.8), (120, 35), (400, 9.8)]), 0);
  });

  test('un tramo en el aire sin golpe no es una caída', () {
    expect(caidasEn([(400, 9.8), (400, 0.4), (2000, 9.8)]), 0);
  });

  test('una lectura baja muy corta no cuenta como aire', () {
    expect(caidasEn([(400, 9.8), (60, 0.4), (120, 32)]), 0);
  });

  test('el golpe que llega tarde no cuenta', () {
    expect(caidasEn([(400, 0.4), (1200, 9.8), (120, 32)]), 0);
  });
}
