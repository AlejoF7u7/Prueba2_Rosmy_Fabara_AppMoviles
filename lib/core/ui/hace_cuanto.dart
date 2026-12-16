import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Muestra la antigüedad de un dato y la actualiza cada segundo.
class HaceCuanto extends StatefulWidget {
  const HaceCuanto(this.instante, {this.prefijo = '', this.estilo, super.key});

  final DateTime instante;
  final String prefijo;
  final TextStyle? estilo;

  @override
  State<HaceCuanto> createState() => _HaceCuantoState();
}

class _HaceCuantoState extends State<HaceCuanto> {
  late final Timer _reloj;

  @override
  void initState() {
    super.initState();
    _reloj = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _reloj.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tiempo = DateTime.now().difference(widget.instante);
    return Text(
      '${widget.prefijo}${textoHaceCuanto(tiempo)}',
      style: widget.estilo,
    );
  }
}

String textoHaceCuanto(Duration tiempo) {
  if (tiempo.inSeconds < 5) return 'ahora mismo';
  if (tiempo.inMinutes < 1) return 'hace ${tiempo.inSeconds} s';
  if (tiempo.inHours < 1) return 'hace ${tiempo.inMinutes} min';
  return 'hace ${tiempo.inHours} h';
}
