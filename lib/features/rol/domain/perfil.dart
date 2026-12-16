enum Rol { andinista, rescatista }

class Perfil {
  const Perfil({required this.id, required this.nombre, required this.rol});

  final String id;
  final String nombre;
  final Rol rol;
}
