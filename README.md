# VigiaAndes

App Flutter para dos personas: el andinista que sube al Cotopaxi o al Chimborazo
y el rescatista de guardia en el refugio. El andinista comparte su posición y el
rescatista la ve en el mapa, consulta el clima en ese punto y conversa con él por
chat. Si el teléfono detecta una posible caída, el andinista tiene 20 segundos
para decir que está bien. Si no responde, se avisa al rescatista. En los dos
casos queda un mensaje del sistema en el chat.

## Puesta en marcha

1. Crea un proyecto en [Supabase](https://supabase.com) y ejecuta completo
   `supabase/schema.sql` en el SQL Editor. Si la base ya existía, vuelve a
   ejecutarlo: agrega el autor `sistema` que usan los mensajes automáticos.
2. En PowerShell, dentro de esta carpeta:

   ```powershell
   powershell -ExecutionPolicy Bypass -File setup.ps1
   ```

   Genera los archivos de Android que faltan, descarga los paquetes, crea
   `env.json`, y corre el análisis y las pruebas.
3. Pon en `env.json` la URL y la clave **pública** del proyecto (la *publishable*
   o *anon*). La `service_role` no va nunca en la app.
4. Ejecuta con `flutter run --dart-define-from-file=env.json` o con F5 en VS Code.

Para probar los dos roles a la vez hacen falta dos teléfonos, o un teléfono y un
emulador.

## APK

```powershell
powershell -ExecutionPolicy Bypass -File generar_apk.ps1
```

Compila en release y copia el resultado a `Escritorio\Prueba2\Rosmy_Fabara_A.apk`.

## Arquitectura

Vertical slicing con Clean Architecture: cada módulo tiene sus tres capas.

```
lib/
  core/          configuración, inyección, errores, tema
  features/
    rol/         perfiles quemados y las pantallas de cada rol
    caida/       acelerómetro, simulador, detector y alertas
    ubicacion/   GPS, posición compartida y mapa
    clima/       Open-Meteo
    chat/        mensajes en tiempo real
```

- `domain`: entidades, contratos y reglas. No importa Supabase ni plugins.
- `data`: implementa los contratos con el sensor, Supabase o la API.
- `presentation`: pantallas y Bloc/Cubit. Solo conoce `domain`.

`core/di/inyeccion.dart` es el único archivo que une cada contrato con su
implementación.

## Sensor real y simulador

El cambio se hace en **Ajustes del sensor** (ícono de la barra superior del
andinista). Ahí están el deslizante y el botón "Simular caída". Las pantallas
muestran la lectura y la etiqueta REAL o SIMULADA sin saber de qué fuente viene.

| Parámetro | Valor inicial |
|---|---|
| En el aire | menos de 3 m/s² durante al menos 100 ms |
| Golpe | más de 25 m/s², hasta 1 s después |
| Tiempo para responder | 20 s |
| Envío de la posición | cada 15 s |

## Limitaciones

- Sin autenticación: quien tenga la clave pública puede leer y escribir en las
  tres tablas. Sirve para este caso ficticio, no para producción.
- El GPS y el acelerómetro trabajan con la app abierta en pantalla.
- Los umbrales no están calibrados con caídas reales.
- El mapa y el clima necesitan conexión. Si el clima falla, se conserva la última
  consulta con su antigüedad.

Mapa © colaboradores de OpenStreetMap. Clima de
[Open-Meteo](https://open-meteo.com) (CC BY 4.0). Tipografía Barlow (OFL).
