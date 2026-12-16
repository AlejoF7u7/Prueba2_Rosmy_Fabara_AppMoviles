import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/env.dart';
import 'core/di/inyeccion.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!Env.completo) {
    runApp(const _FaltaConfiguracion());
    return;
  }
  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabaseKey,
  );
  configurarDependencias(Supabase.instance.client);
  runApp(const VigiaAndesApp());
}

class _FaltaConfiguracion extends StatelessWidget {
  const _FaltaConfiguracion();

  @override
  Widget build(BuildContext context) => const MaterialApp(
        home: Scaffold(
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Faltan los datos de Supabase. Crea env.json a partir de '
                'env.example.json y ejecuta la app con '
                '--dart-define-from-file=env.json.',
              ),
            ),
          ),
        ),
      );
}
