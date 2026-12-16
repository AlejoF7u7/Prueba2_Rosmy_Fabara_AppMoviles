import 'package:material_ui/material_ui.dart';

import '../tema/tema.dart';

/// Mensaje de error en línea, con una acción opcional para reintentar.
class Aviso extends StatelessWidget {
  const Aviso(this.mensaje, {this.alReintentar, super.key});

  final String mensaje;
  final VoidCallback? alReintentar;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        decoration: const BoxDecoration(
          border: Border(left: BorderSide(color: Paleta.roca, width: 3)),
          color: Paleta.nieve,
        ),
        child: Row(
          children: [
            Expanded(child: Text(mensaje)),
            if (alReintentar != null)
              TextButton(
                onPressed: alReintentar,
                child: const Text('Reintentar'),
              ),
          ],
        ),
      );
}
