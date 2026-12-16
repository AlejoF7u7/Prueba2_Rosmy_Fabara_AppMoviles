/// Valores que entran al compilar con --dart-define-from-file=env.json.
abstract final class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseKey = String.fromEnvironment('SUPABASE_KEY');

  static bool get completo => supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty;
}
