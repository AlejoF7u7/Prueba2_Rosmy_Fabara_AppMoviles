import 'package:flutter_map/flutter_map.dart';
// latlong2 también define una clase Path, que chocaría con la de dibujo.
import 'package:latlong2/latlong.dart' show LatLng;
import 'package:material_ui/material_ui.dart';

import '../../../core/tema/tema.dart';
import '../domain/posicion.dart';

/// Mapa de OpenStreetMap con la posición del andinista.
class MapaAndinista extends StatefulWidget {
  const MapaAndinista({
    required this.posicion,
    this.enAlerta = false,
    super.key,
  });

  final Posicion? posicion;
  final bool enAlerta;

  @override
  State<MapaAndinista> createState() => _MapaAndinistaState();
}

class _MapaAndinistaState extends State<MapaAndinista> {
  /// Mientras no llega una posición, el mapa muestra el Cotopaxi.
  static const _cotopaxi = LatLng(-0.6806, -78.4378);

  final _mapa = MapController();
  bool _listo = false;

  LatLng? get _punto {
    final posicion = widget.posicion;
    return posicion == null
        ? null
        : LatLng(posicion.latitud, posicion.longitud);
  }

  @override
  void didUpdateWidget(MapaAndinista anterior) {
    super.didUpdateWidget(anterior);
    // Solo se centra con la primera posición, para no mover el mapa mientras
    // el rescatista lo está revisando.
    if (anterior.posicion == null && widget.posicion != null) _centrar();
  }

  @override
  void dispose() {
    _mapa.dispose();
    super.dispose();
  }

  void _centrar() {
    final punto = _punto;
    if (_listo && punto != null) _mapa.move(punto, 15);
  }

  @override
  Widget build(BuildContext context) {
    final punto = _punto;
    final color = widget.enAlerta ? Paleta.rescate : Paleta.laguna;
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapa,
          options: MapOptions(
            initialCenter: punto ?? _cotopaxi,
            initialZoom: punto == null ? 12 : 15,
            minZoom: 5,
            maxZoom: 18,
            backgroundColor: Paleta.hielo,
            onMapReady: () {
              _listo = true;
              _centrar();
            },
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              // OpenStreetMap bloquea las peticiones que no se identifican.
              userAgentPackageName: 'com.refugio.vigiaandes',
              maxNativeZoom: 19,
            ),
            if (punto != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: punto,
                    width: 44,
                    height: 44,
                    child: CustomPaint(painter: _MarcaPainter(color)),
                  ),
                ],
              ),
          ],
        ),
        Positioned(
          left: 0,
          bottom: 0,
          child: Container(
            color: Paleta.nieve.withValues(alpha: 0.85),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: const Text(
              '© colaboradores de OpenStreetMap',
              style: TextStyle(fontSize: 11),
            ),
          ),
        ),
        if (punto != null)
          Positioned(
            right: 12,
            bottom: 12,
            child: IconButton.filled(
              tooltip: 'Centrar en el andinista',
              onPressed: _centrar,
              icon: const Icon(Icons.my_location),
            ),
          ),
      ],
    );
  }
}

/// Triángulo de cumbre, como el de las cartas topográficas.
class _MarcaPainter extends CustomPainter {
  const _MarcaPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final triangulo = Path()
      ..moveTo(size.width / 2, size.height * 0.12)
      ..lineTo(size.width * 0.9, size.height * 0.84)
      ..lineTo(size.width * 0.1, size.height * 0.84)
      ..close();
    canvas
      ..drawPath(triangulo, Paint()..color = color)
      ..drawPath(
        triangulo,
        Paint()
          ..color = Paleta.nieve
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 3,
      )
      ..drawCircle(
        Offset(size.width / 2, size.height * 0.6),
        4,
        Paint()..color = Paleta.nieve,
      );
  }

  @override
  bool shouldRepaint(_MarcaPainter anterior) => anterior.color != color;
}
