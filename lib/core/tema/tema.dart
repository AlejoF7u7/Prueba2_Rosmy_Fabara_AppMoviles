import 'package:material_ui/material_ui.dart';

/// Colores tomados del páramo y la roca. El naranja se usa solo para alertas.
abstract final class Paleta {
  static const roca = Color(0xFF262B2A);
  static const rocaClara = Color(0xFF5B6462);
  static const hielo = Color(0xFFEDF1EF);
  static const nieve = Color(0xFFFAFBFA);
  static const linea = Color(0xFFC9D2CE);
  static const laguna = Color(0xFF1F5A60);
  static const rescate = Color(0xFFD9480F);
}

/// Estilos para rótulos y cifras: letra condensada, como la señalética de ruta.
abstract final class Rotulos {
  static const cifra = TextStyle(
    fontFamily: 'BarlowCondensed',
    fontWeight: FontWeight.w600,
    height: 1,
    fontFeatures: [FontFeature.tabularFigures()],
  );
  static const titulo = TextStyle(
    fontFamily: 'BarlowCondensed',
    fontWeight: FontWeight.w600,
    fontSize: 28,
    height: 1.1,
  );
  static const detalle = TextStyle(fontSize: 14, color: Paleta.rocaClara);
}

ThemeData crearTema() {
  const esquema = ColorScheme.light(
    primary: Paleta.laguna,
    onPrimary: Paleta.nieve,
    secondary: Paleta.roca,
    onSecondary: Paleta.nieve,
    surface: Paleta.hielo,
    onSurface: Paleta.roca,
    error: Paleta.rescate,
    onError: Paleta.nieve,
  );
  const forma = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(4)),
  );
  const textoBoton = TextStyle(
    fontFamily: 'BarlowCondensed',
    fontWeight: FontWeight.w600,
    fontSize: 20,
  );
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Barlow',
    colorScheme: esquema,
    scaffoldBackgroundColor: Paleta.hielo,
    dividerColor: Paleta.linea,
    appBarTheme: const AppBarTheme(
      backgroundColor: Paleta.hielo,
      foregroundColor: Paleta.roca,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'BarlowCondensed',
        fontWeight: FontWeight.w600,
        fontSize: 24,
        color: Paleta.roca,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 56),
        shape: forma,
        textStyle: textoBoton,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 56),
        shape: forma,
        foregroundColor: Paleta.roca,
        side: const BorderSide(color: Paleta.roca),
        textStyle: textoBoton,
      ),
    ),
  );
}
