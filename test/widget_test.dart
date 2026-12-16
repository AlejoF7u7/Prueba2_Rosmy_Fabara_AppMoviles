import 'package:vigiaandes/features/rol/data/perfil_repository_quemado.dart';
import 'package:vigiaandes/features/rol/domain/perfil.dart';
import 'package:vigiaandes/features/rol/presentation/rol_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('cada botón entra con su perfil, sin login', (tester) async {
    final elegidos = <Rol>[];
    await tester.pumpWidget(
      MaterialApp(
        home: RolPage(
          perfiles: const PerfilRepositoryQuemado(),
          alElegir: (_, perfil) => elegidos.add(perfil.rol),
        ),
      ),
    );
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Entrar como andinista'), findsOneWidget);
    expect(find.text('Entrar como rescatista'), findsOneWidget);
    await tester.tap(find.byKey(const Key('rol-andinista')));
    await tester.tap(find.byKey(const Key('rol-rescatista')));
    expect(elegidos, [Rol.andinista, Rol.rescatista]);
  });
}
