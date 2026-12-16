import 'package:material_ui/material_ui.dart';

import '../../../core/tema/tema.dart';
import '../../../core/ui/curvas_de_nivel.dart';
import '../domain/perfil.dart';
import '../domain/perfil_repository.dart';

class RolPage extends StatelessWidget {
  const RolPage({
    required this.perfiles,
    required this.alElegir,
    super.key,
  });

  final PerfilRepository perfiles;
  final void Function(BuildContext context, Perfil perfil) alElegir;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: CurvasDeNivel(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(),
                  Text(
                    'VigiaAndes',
                    style: Rotulos.titulo.copyWith(fontSize: 64),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Cotopaxi y Chimborazo, en contacto con el refugio.',
                    style: TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 40),
                  FilledButton(
                    key: const Key('rol-andinista'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(84),
                      textStyle: Rotulos.titulo,
                    ),
                    onPressed: () =>
                        alElegir(context, perfiles.obtener(Rol.andinista)),
                    child: const Text('Entrar como andinista'),
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton(
                    key: const Key('rol-rescatista'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(84),
                      backgroundColor: Paleta.hielo,
                      textStyle: Rotulos.titulo,
                    ),
                    onPressed: () =>
                        alElegir(context, perfiles.obtener(Rol.rescatista)),
                    child: const Text('Entrar como rescatista'),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      );
}
