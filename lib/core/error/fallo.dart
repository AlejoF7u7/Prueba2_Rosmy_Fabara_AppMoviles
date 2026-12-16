/// Error con un mensaje que ya se puede mostrar a la persona.
///
/// La capa data traduce a [Fallo] las excepciones de cada librería, así la
/// interfaz no conoce los errores de Supabase, del GPS ni del clima.
class Fallo implements Exception {
  const Fallo(this.mensaje);

  final String mensaje;

  @override
  String toString() => mensaje;
}

String mensajeDe(Object error) =>
    error is Fallo ? error.mensaje : 'Ocurrió un error inesperado.';
