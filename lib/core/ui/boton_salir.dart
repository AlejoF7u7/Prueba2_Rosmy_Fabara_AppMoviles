import 'package:material_ui/material_ui.dart';

/// Botón "Salir" de la barra superior: cierra la pantalla del rol y vuelve
/// al inicio. [antesDeSalir] corre primero, por ejemplo para dejar de
/// compartir la posición.
class BotonSalir extends StatelessWidget {
  const BotonSalir({this.antesDeSalir, super.key});

  final Future<void> Function()? antesDeSalir;

  Future<void> _salir(BuildContext context) async {
    await antesDeSalir?.call();
    if (!context.mounted) return;
    Navigator.of(context).popUntil((ruta) => ruta.isFirst);
  }

  @override
  Widget build(BuildContext context) => TextButton.icon(
        key: const Key('salir'),
        onPressed: () => _salir(context),
        icon: const Icon(Icons.logout),
        label: const Text('Salir'),
      );
}
