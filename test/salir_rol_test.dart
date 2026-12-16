import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vigiaandes/core/ui/boton_salir.dart';
import 'package:vigiaandes/features/ubicacion/domain/posicion.dart';
import 'package:vigiaandes/features/ubicacion/domain/ubicacion_repository.dart';
import 'package:vigiaandes/features/ubicacion/presentation/compartir_ubicacion_cubit.dart';

class _GpsFalso implements UbicacionRepository {
  final gps = StreamController<Posicion>.broadcast();
  final enviadas = <Posicion>[];

  @override
  Posicion? get ultimaConocida => null;

  @override
  Stream<Posicion> observarGps() => gps.stream;

  @override
  Future<void> compartir(String andinistaId, Posicion posicion) async =>
      enviadas.add(posicion);

  @override
  Stream<Posicion?> observarCompartida(String andinistaId) =>
      const Stream.empty();
}

Posicion _punto(double latitud) =>
    Posicion(latitud: latitud, longitud: -78.43, registradaEn: DateTime(2026));

void main() {
  test('al salir del rol, la app deja de enviar posiciones', () async {
    final repo = _GpsFalso();
    final cubit = CompartirUbicacionCubit(repo, andinistaId: 'a1');

    repo.gps.add(_punto(-0.68));
    await pumpEventQueue();
    expect(repo.enviadas, hasLength(1));

    await cubit.detener();
    repo.gps.add(_punto(-0.69));
    await pumpEventQueue();
    expect(repo.enviadas, hasLength(1));

    await cubit.close();
  });

  test('la posición se guarda cada 15 segundos', () async {
    final repo = _GpsFalso();
    final porDefecto = CompartirUbicacionCubit(repo, andinistaId: 'a1');
    expect(porDefecto.intervaloEnvio, const Duration(seconds: 15));
    await porDefecto.close();

    // Con un intervalo corto se comprueba que guarda en cada vuelta, aunque
    // el GPS no entregue una posición nueva.
    final cubit = CompartirUbicacionCubit(
      repo,
      andinistaId: 'a1',
      intervaloEnvio: const Duration(milliseconds: 100),
    );
    repo.gps.add(_punto(-0.68));
    await pumpEventQueue();
    expect(repo.enviadas, hasLength(1));
    await Future<void>.delayed(const Duration(milliseconds: 350));
    expect(repo.enviadas.length, greaterThanOrEqualTo(3));
    await cubit.close();
  });

  testWidgets('"Salir" vuelve a la pantalla de inicio', (tester) async {
    var detenido = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => Scaffold(
                    appBar: AppBar(
                      automaticallyImplyLeading: false,
                      title: const Text('Pantalla del rol'),
                      actions: [
                        BotonSalir(antesDeSalir: () async => detenido = true),
                      ],
                    ),
                  ),
                ),
              ),
              child: const Text('Inicio'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();
    expect(find.text('Pantalla del rol'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);

    await tester.tap(find.byKey(const Key('salir')));
    await tester.pumpAndSettle();
    expect(find.text('Pantalla del rol'), findsNothing);
    expect(find.text('Inicio'), findsOneWidget);
    expect(detenido, isTrue);
  });
}
