import 'package:material_ui/material_ui.dart';

import '../../../core/tema/tema.dart';
import '../domain/lectura_acelerometro.dart';

/// Cifra del acelerómetro, su origen y un trazo de los últimos segundos.
///
/// Es el mismo widget para el sensor y el simulador: solo muestra la lectura
/// que recibe.
class PanelLectura extends StatefulWidget {
  const PanelLectura(this.lectura, {super.key});

  final LecturaAcelerometro? lectura;

  @override
  State<PanelLectura> createState() => _PanelLecturaState();
}

class _PanelLecturaState extends State<PanelLectura> {
  static const _maximo = 120;
  List<double> _trazo = const [];

  @override
  void didUpdateWidget(PanelLectura anterior) {
    super.didUpdateWidget(anterior);
    final lectura = widget.lectura;
    if (lectura == null || identical(lectura, anterior.lectura)) return;
    final nuevo = [..._trazo, lectura.magnitud];
    _trazo =
        nuevo.length > _maximo ? nuevo.sublist(nuevo.length - _maximo) : nuevo;
  }

  @override
  Widget build(BuildContext context) {
    final lectura = widget.lectura;
    final valor = lectura == null
        ? '--'
        : lectura.magnitud.toStringAsFixed(1).replaceAll('.', ',');
    final origen = switch (lectura?.origen) {
      OrigenLectura.real => 'REAL',
      OrigenLectura.simulada => 'SIMULADA',
      null => 'SIN LECTURA',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(valor, style: Rotulos.cifra.copyWith(fontSize: 56)),
            const SizedBox(width: 6),
            const Padding(
              padding: EdgeInsets.only(bottom: 6),
              child: Text('m/s²', style: Rotulos.detalle),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(border: Border.all(color: Paleta.roca)),
              child: Text(origen, style: Rotulos.cifra.copyWith(fontSize: 16)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 72,
          width: double.infinity,
          child: CustomPaint(painter: _TrazoPainter(_trazo, _maximo)),
        ),
      ],
    );
  }
}

class _TrazoPainter extends CustomPainter {
  const _TrazoPainter(this.valores, this.maximo);

  static const _tope = 40.0;
  final List<double> valores;
  final int maximo;

  @override
  void paint(Canvas canvas, Size size) {
    double altura(double valor) =>
        size.height * (1 - valor.clamp(0.0, _tope) / _tope);

    final guia = Paint()
      ..color = Paleta.linea
      ..strokeWidth = 1;
    // Base y línea de referencia del teléfono quieto.
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      guia,
    );
    canvas.drawLine(
      Offset(0, altura(9.8)),
      Offset(size.width, altura(9.8)),
      guia,
    );

    if (valores.length < 2) return;
    final paso = size.width / (maximo - 1);
    final inicio = size.width - paso * (valores.length - 1);
    final camino = Path()..moveTo(inicio, altura(valores.first));
    for (var i = 1; i < valores.length; i++) {
      camino.lineTo(inicio + paso * i, altura(valores[i]));
    }
    canvas.drawPath(
      camino,
      Paint()
        ..color = Paleta.roca
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_TrazoPainter anterior) => anterior.valores != valores;
}
