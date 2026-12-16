class Mensaje {
  const Mensaje({
    required this.autorId,
    required this.texto,
    required this.enviadoEn,
  });

  /// Autor de los mensajes que escribe la app, no una persona.
  static const sistema = 'sistema';

  final String autorId;
  final String texto;
  final DateTime enviadoEn;

  bool get esDelSistema => autorId == sistema;
}
