import 'dart:async';

/// Vuelve a abrir un stream cuando falla.
///
/// En la montaña la señal se corta: si el stream de Supabase termina con
/// error, se avisa y se intenta de nuevo después de [espera].
Stream<T> streamReconectable<T>(
  Stream<T> Function() abrir, {
  Duration espera = const Duration(seconds: 5),
}) {
  late final StreamController<T> salida;
  StreamSubscription<T>? suscripcion;
  Timer? reintento;

  void conectar() {
    suscripcion = abrir().listen(
      salida.add,
      onError: (Object error, StackTrace traza) {
        salida.addError(error, traza);
        unawaited(suscripcion?.cancel());
        suscripcion = null;
        reintento?.cancel();
        reintento = Timer(espera, conectar);
      },
    );
  }

  salida = StreamController<T>(
    onListen: conectar,
    onCancel: () async {
      reintento?.cancel();
      await suscripcion?.cancel();
    },
  );
  return salida.stream;
}
