import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vigiaandes/core/error/fallo.dart';
import 'package:vigiaandes/features/chat/domain/chat_repository.dart';
import 'package:vigiaandes/features/chat/domain/mensaje.dart';
import 'package:vigiaandes/features/chat/presentation/chat_cubit.dart';
import 'package:vigiaandes/features/chat/presentation/chat_page.dart';
import 'package:vigiaandes/features/clima/domain/clima.dart';
import 'package:vigiaandes/features/clima/domain/clima_repository.dart';
import 'package:vigiaandes/features/clima/presentation/clima_cubit.dart';
import 'package:vigiaandes/features/clima/presentation/panel_clima.dart';
import 'package:vigiaandes/features/ubicacion/domain/posicion.dart';

class _ChatConHistorial implements ChatRepository {
  _ChatConHistorial(this.mensajes);

  final List<Mensaje> mensajes;

  @override
  Stream<List<Mensaje>> observar() => Stream.value(mensajes);

  @override
  Future<void> enviar({required String autorId, required String texto}) async {}
}

class _ClimaCaido implements ClimaRepository {
  @override
  Future<Clima> consultar(Posicion posicion) async =>
      throw const Fallo('El servicio de clima respondió 503.');
}

void main() {
  testWidgets(
      '5.2: el historial sale en orden y los mensajes del sistema se '
      'distinguen', (tester) async {
    final cubit = ChatCubit(
      _ChatConHistorial([
        Mensaje(
          autorId: 'andinista-1',
          texto: 'Salgo del refugio',
          enviadoEn: DateTime(2026, 12, 16, 8),
        ),
        Mensaje(
          autorId: Mensaje.sistema,
          texto: 'El andinista está bien',
          enviadoEn: DateTime(2026, 12, 16, 9),
        ),
        Mensaje(
          autorId: 'rescatista-1',
          texto: 'Recibido',
          enviadoEn: DateTime(2026, 12, 16, 10),
        ),
      ]),
      autorId: 'rescatista-1',
    );
    addTearDown(cubit.close);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const ChatPage(nombreDelOtro: 'Tamia'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final y = [
      'Salgo del refugio',
      'El andinista está bien',
      'Recibido',
    ].map((t) => tester.getTopLeft(find.text(t)).dy).toList();
    expect(y[0] < y[1] && y[1] < y[2], isTrue);

    expect(find.byKey(const Key('mensaje-sistema')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('mensaje-sistema')),
        matching: find.text('El andinista está bien'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('4.2: si el clima falla se ve el mensaje y Reintentar',
      (tester) async {
    final cubit = ClimaCubit(_ClimaCaido());
    addTearDown(cubit.close);
    final posicion = Posicion(
      latitud: -0.68,
      longitud: -78.43,
      registradaEn: DateTime(2026),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: PanelClima(posicion: posicion),
          ),
        ),
      ),
    );
    await cubit.consultar(posicion);
    await tester.pump();

    expect(find.text('No se pudo obtener el clima'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });
}
