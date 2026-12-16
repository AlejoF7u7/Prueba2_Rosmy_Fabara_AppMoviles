import '../domain/perfil.dart';
import '../domain/perfil_repository.dart';

/// Los dos perfiles están definidos en la app: no hay registro ni login.
class PerfilRepositoryQuemado implements PerfilRepository {
  const PerfilRepositoryQuemado();

  static const _andinista = Perfil(
    id: 'andinista-1',
    nombre: 'Tamia Quishpe',
    rol: Rol.andinista,
  );
  static const _rescatista = Perfil(
    id: 'rescatista-1',
    nombre: 'Marco Toaquiza',
    rol: Rol.rescatista,
  );

  @override
  Perfil obtener(Rol rol) => switch (rol) {
        Rol.andinista => _andinista,
        Rol.rescatista => _rescatista,
      };
}
