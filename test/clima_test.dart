import 'package:vigiaandes/core/error/fallo.dart';
import 'package:vigiaandes/features/clima/data/clima_repository_open_meteo.dart';
import 'package:vigiaandes/features/clima/presentation/clima_cubit.dart';
import 'package:vigiaandes/features/ubicacion/domain/posicion.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _cuerpo = '{"current":{"temperature_2m":-2.4,"apparent_temperature":-9,'
    '"wind_speed_10m":38.5,"wind_gusts_10m":61,"weather_code":73}}';

void main() {
  final posicion = Posicion(
    latitud: -0.6806,
    longitud: -78.4378,
    altitud: 4864,
    registradaEn: DateTime(2026),
  );

  test('pide el clima en la posición y altitud del andinista', () async {
    late Uri pedida;
    final repositorio = ClimaRepositoryOpenMeteo(
      MockClient((solicitud) async {
        pedida = solicitud.url;
        return http.Response(_cuerpo, 200);
      }),
    );
    final clima = await repositorio.consultar(posicion);
    expect(pedida.queryParameters['latitude'], '-0.6806');
    expect(pedida.queryParameters['longitude'], '-78.4378');
    expect(pedida.queryParameters['elevation'], '4864');
    expect(clima.temperatura, -2.4);
    expect(clima.descripcion, 'Nieve');
  });

  test('un error del servicio llega como mensaje entendible', () {
    final repositorio = ClimaRepositoryOpenMeteo(
      MockClient((_) async => http.Response('', 503)),
    );
    expect(repositorio.consultar(posicion), throwsA(isA<Fallo>()));
  });

  test('si falla, se conserva el último clima', () async {
    var disponible = true;
    final cubit = ClimaCubit(
      ClimaRepositoryOpenMeteo(
        MockClient(
          (_) async => http.Response(_cuerpo, disponible ? 200 : 503),
        ),
      ),
    );
    await cubit.consultar(posicion);
    disponible = false;
    await cubit.consultar(posicion);
    expect(cubit.state.clima!.temperatura, -2.4);
    expect(cubit.state.error, isNotNull);
    await cubit.close();
  });
}
