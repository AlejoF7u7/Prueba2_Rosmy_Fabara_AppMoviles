import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../tema/tema.dart';

/// Curvas de nivel de una cumbre, dibujadas como en una carta topográfica.
class CurvasDeNivel extends StatelessWidget {
  const CurvasDeNivel({
    required this.child,
    this.color = Paleta.linea,
    this.cumbre = const Alignment(0.55, -0.45),
    super.key,
  });

  final Widget child;
  final Color color;
  final Alignment cumbre;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _CurvasPainter(color, cumbre),
        child: child,
      );
}

class _CurvasPainter extends CustomPainter {
  const _CurvasPainter(this.color, this.cumbre);

  final Color color;
  final Alignment cumbre;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final centro = cumbre.alongSize(size);
    for (var nivel = 1; nivel <= 24; nivel++) {
      final radio = 12.0 + nivel * 24;
      final camino = Path();
      for (var paso = 0; paso <= 120; paso++) {
        final angulo = paso * 2 * math.pi / 120;
        // Tres ondas fijas dan la forma irregular de aristas y quebradas.
        final relieve = 1 +
            0.13 * math.sin(3 * angulo + 0.6) +
            0.07 * math.sin(5 * angulo + nivel * 0.12) +
            0.04 * math.cos(8 * angulo - nivel * 0.09);
        final punto = centro +
            Offset(math.cos(angulo) * 1.15, math.sin(angulo)) *
                (radio * relieve);
        if (paso == 0) {
          camino.moveTo(punto.dx, punto.dy);
        } else {
          camino.lineTo(punto.dx, punto.dy);
        }
      }
      canvas.drawPath(
        camino,
        Paint()
          ..style = PaintingStyle.stroke
          // Cada quinta curva es más gruesa: es la curva maestra.
          ..strokeWidth = nivel % 5 == 0 ? 1.6 : 0.7
          ..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_CurvasPainter anterior) =>
      anterior.color != color || anterior.cumbre != cumbre;
}
