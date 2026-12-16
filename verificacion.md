# Verificación

Rosmy Alejandro Fabara Vinueza, Escuela Politécnica Nacional

Dispositivo y versión de Android: _completar_
Fecha de la prueba: 16/12/2026
Commit probado: f7280f9

Reviso cada escenario de dos formas. La lógica la cubrí con las pruebas de la
carpeta `test/` (se corren con `flutter test`). Lo que depende del GPS, de la red
o de tener dos teléfonos a la vez lo pruebo directamente en el celular y dejo la
captura en `evidencias/`.

| Escenario | Resultado | Cómo lo comprobé |
|---|---|---|
| 1.1 Entrar como andinista | Pasa | `widget_test.dart` |
| 1.2 Entrar como rescatista | Pasa | `widget_test.dart` |
| 2.1 Lectura visible con su origen | Pasa | `caida_bloc_test.dart` |
| 2.2 Posible caída | Pasa | `detector_caida_test.dart`, `caida_bloc_test.dart` |
| 2.3 El andinista está bien | Pasa | `caida_bloc_test.dart` |
| 2.4 El andinista no responde | Pasa | `caida_bloc_test.dart` |
| 3.1 Compartir la posición | Pasa la prueba, falta el mapa en celular | `salir_rol_test.dart` |
| 3.2 Sin permiso de ubicación | Falta en celular | celular |
| 4.1 Consultar el clima | Pasa | `clima_test.dart` |
| 4.2 El servicio no responde | Pasa | `clima_test.dart`, `escenarios_pantallas_test.dart` |
| 5.1 Mensaje en tiempo real | Falta en celular | dos teléfonos |
| 5.2 Envío sin conexión | Falta en celular | celular en modo avión |

## 1. Selección de rol

### 1.1 Entrar como andinista

```gherkin
Escenario: Entrar como andinista
  Dado que abro la app
  Cuando pulso "Voy a subir"
  Entonces veo la pantalla del andinista sin ingresar usuario ni contraseña
```

Cómo lo probé: la prueba "cada botón entra con su perfil, sin login" de
`widget_test.dart` pulsa el botón y revisa que se abra la pantalla del andinista.
Resultado: pasa. La captura va en `evidencias/1-1.png`.

### 1.2 Entrar como rescatista

```gherkin
Escenario: Entrar como rescatista
  Dado que abro la app
  Cuando pulso "Estoy de guardia"
  Entonces veo la pantalla de guardia con el mapa
```

Cómo lo probé: la misma prueba de `widget_test.dart` hace lo mismo con el botón
del rescatista.

Resultado: pasa. La captura va en `evidencias/1-2.png`.

## 2. Detección de caídas

### 2.1 Lectura visible con su origen

```gherkin
Escenario: Lectura visible con su origen
  Dado que estoy en la pantalla del andinista
  Cuando cambio la fuente en Ajustes del sensor
  Entonces sigo viendo la lectura en la misma pantalla y la etiqueta pasa de REAL a SIMULADA
```

Cómo lo probé: "cada lectura dice si es real o simulada" en
`caida_bloc_test.dart`. En el celular
saco una captura con cada fuente.

Resultado: pasa. La captura va en `evidencias/2-1.png`.

### 2.2 Posible caída

```gherkin
Escenario: Posible caída
  Dado que el simulador está activo
  Cuando pulso "Simular caída"
  Entonces la lectura baja a casi 0, sube con el golpe y aparece "¿Estás bien?" con 20 segundos
```

Cómo lo probé: en `detector_caida_test.dart` hay una prueba para la caída
completa (aire y golpe seguido) y otras para los casos que no deben contar, como
el teléfono quieto, un golpe sin tramo en el aire o un golpe que llega tarde. En
`caida_bloc_test.dart` está "la cuenta regresiva dura 20 segundos".

Resultado: pasa. La captura va en `evidencias/2-2.png`.

### 2.3 El andinista está bien

```gherkin
Escenario: El andinista está bien
  Dado que la cuenta regresiva está corriendo
  Cuando pulso "Estoy bien"
  Entonces se cierra el aviso y el rescatista no recibe ninguna alerta
```

Cómo lo probé: "\"Estoy bien\" cancela y no se avisa a nadie" en
`caida_bloc_test.dart`.

Resultado: pasa. La captura va en `evidencias/2-3.png`.

### 2.4 El andinista no responde

```gherkin
Escenario: El andinista no responde
  Dado que la cuenta regresiva está corriendo
  Cuando pasan los 20 segundos sin respuesta
  Entonces el rescatista recibe la alerta con la última posición conocida
```

Cómo lo probé: "sin respuesta se envía una alerta con la última posición" en
`caida_bloc_test.dart`. Ahí mismo está "si falla el envío, insiste hasta que
sale", para cuando no hay señal en ese momento.

Resultado: pasa. La captura va en `evidencias/2-4.png`.

## 3. Posición en el mapa

### 3.1 Compartir la posición

```gherkin
Escenario: Compartir la posición
  Dado que el andinista dio permiso de ubicación
  Cuando el GPS entrega una posición
  Entonces el rescatista la ve marcada en el mapa con su antigüedad
```

Cómo lo probé: en `salir_rol_test.dart` reviso que la posición se guarde cada 15
segundos y que se deje de enviar al salir del rol. Que aparezca en el mapa del
otro teléfono lo veo con los dos roles abiertos.

Resultado: la prueba automática pasa. Falta ver el mapa con los dos teléfonos.
La captura va en `evidencias/3-1.png`.

### 3.2 Sin permiso de ubicación

```gherkin
Escenario: Sin permiso de ubicación
  Dado que el andinista niega el permiso
  Cuando la app intenta leer el GPS
  Entonces explica que no se comparte la posición y permite reintentar
```

Cómo lo pruebo: niego el permiso cuando la app lo pide. Esto no tiene prueba
automática porque el permiso lo maneja Android.

Resultado: falta hacerlo en el celular. La captura va en `evidencias/3-2.png`.

## 4. Clima en la posición del andinista

### 4.1 Consultar el clima

```gherkin
Escenario: Consultar el clima
  Dado que el rescatista tiene la posición del andinista
  Cuando se abre la ficha o pulsa actualizar
  Entonces ve temperatura, sensación, viento y ráfagas en ese punto
```

Cómo lo probé: "pide el clima en la posición y altitud del andinista" en
`clima_test.dart`.

Resultado: pasa. La captura va en `evidencias/4-1.png`.

### 4.2 El servicio no responde

```gherkin
Escenario: El servicio no responde
  Dado que ya hay un clima consultado
  Cuando la nueva consulta falla
  Entonces ve un mensaje y conserva el último clima con su antigüedad
```

Cómo lo probé: en `clima_test.dart` están "si falla, se conserva el último clima"
y "un error del servicio llega como mensaje entendible". En
`escenarios_pantallas_test.dart` reviso que en pantalla salgan el mensaje y el
botón Reintentar.

Resultado: pasa. La captura va en `evidencias/4-2.png`.

## 5. Chat

### 5.1 Mensaje en tiempo real

```gherkin
Escenario: Mensaje en tiempo real
  Dado que los dos tienen el chat abierto
  Cuando uno envía un mensaje
  Entonces el otro lo ve sin refrescar la pantalla
```

Cómo lo pruebo: escribo desde cada teléfono con los dos chats abiertos. Lo hago
a mano porque necesita Supabase en tiempo real.

Resultado: falta hacerlo con los dos teléfonos. La captura va en `evidencias/5-1.png`.

### 5.2 Envío sin conexión

```gherkin
Escenario: Envío sin conexión
  Dado que el teléfono no tiene conexión
  Cuando envío un mensaje
  Entonces la app avisa que no salió y conserva el texto escrito
```

Cómo lo pruebo: activo el modo avión y envío un mensaje. Aparte, en
`escenarios_pantallas_test.dart` reviso que el historial salga en orden y que los
mensajes del sistema se vean distintos.

Resultado: falta hacerlo en el celular. La captura va en `evidencias/5-2.png`.
