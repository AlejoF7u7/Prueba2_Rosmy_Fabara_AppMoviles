import 'package:geolocator/geolocator.dart';

import '../../../core/error/fallo.dart';
import '../domain/posicion.dart';

class GpsDatasource {
  const GpsDatasource();

  Stream<Posicion> posiciones() async* {
    await _pedirAcceso();
    yield* Geolocator.getPositionStream(
      locationSettings: AndroidSettings(
        accuracy: LocationAccuracy.high,
        // Lee más seguido de lo que se envía (cada 15 s), para que cada
        // envío lleve una posición reciente.
        intervalDuration: const Duration(seconds: 5),
      ),
    ).map(
      (p) => Posicion(
        latitud: p.latitude,
        longitud: p.longitude,
        // El plugin devuelve 0 cuando el teléfono no conoce la altitud.
        altitud: p.altitude == 0 ? null : p.altitude,
        registradaEn: p.timestamp.toLocal(),
      ),
    );
  }

  /// Para qué se pide la ubicación. Se muestra cuando falta el permiso.
  static const paraQue =
      'La ubicación se necesita para que el rescatista del refugio vea en el '
      'mapa dónde estás y pueda ir a ayudarte si sufres una caída.';

  Future<void> _pedirAcceso() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const Fallo('Activa la ubicación del teléfono. $paraQue');
    }
    var permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
    }
    if (permiso == LocationPermission.deniedForever) {
      throw const Fallo(
        'No diste permiso de ubicación. $paraQue Actívalo en los ajustes de '
        'Android.',
      );
    }
    if (permiso == LocationPermission.denied) {
      throw const Fallo(
        'No diste permiso de ubicación. $paraQue Pulsa Reintentar para '
        'darlo.',
      );
    }
  }
}
