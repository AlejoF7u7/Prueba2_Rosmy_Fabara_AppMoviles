import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/error/fallo.dart';
import '../../ubicacion/domain/posicion.dart';
import '../domain/clima.dart';
import '../domain/clima_repository.dart';

/// Open-Meteo no pide clave ni cuenta.
class ClimaRepositoryOpenMeteo implements ClimaRepository {
  const ClimaRepositoryOpenMeteo(this._http);

  final http.Client _http;

  @override
  Future<Clima> consultar(Posicion posicion) async {
    final altitud = posicion.altitud;
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': posicion.latitud.toStringAsFixed(4),
      'longitude': posicion.longitud.toStringAsFixed(4),
      // Con la altitud, la temperatura se ajusta al punto de la montaña.
      if (altitud != null) 'elevation': altitud.toStringAsFixed(0),
      'current': 'temperature_2m,apparent_temperature,wind_speed_10m,'
          'wind_gusts_10m,weather_code',
    });
    try {
      final respuesta =
          await _http.get(uri).timeout(const Duration(seconds: 10));
      if (respuesta.statusCode != 200) {
        throw Fallo('El servicio de clima respondió ${respuesta.statusCode}.');
      }
      final json = jsonDecode(respuesta.body) as Map<String, dynamic>;
      final actual = json['current'] as Map<String, dynamic>;
      double leer(String campo) => (actual[campo] as num).toDouble();
      return Clima(
        temperatura: leer('temperature_2m'),
        sensacion: leer('apparent_temperature'),
        viento: leer('wind_speed_10m'),
        rafagas: leer('wind_gusts_10m'),
        descripcion: describirCodigo((actual['weather_code'] as num).toInt()),
        consultadoEn: DateTime.now(),
      );
    } on Fallo {
      rethrow;
    } catch (_) {
      throw const Fallo('No se pudo consultar el clima. Revisa la conexión.');
    }
  }
}

/// Traduce el código WMO que entrega Open-Meteo.
String describirCodigo(int codigo) => switch (codigo) {
      0 => 'Despejado',
      1 || 2 => 'Parcialmente nublado',
      3 => 'Nublado',
      45 || 48 => 'Neblina',
      >= 51 && <= 57 => 'Llovizna',
      >= 61 && <= 67 => 'Lluvia',
      >= 71 && <= 77 => 'Nieve',
      >= 80 && <= 82 => 'Chubascos',
      85 || 86 => 'Chubascos de nieve',
      >= 95 && <= 99 => 'Tormenta eléctrica',
      _ => 'Condición desconocida',
    };
