/// Connexion au projet Supabase qui porte le classement.
///
/// L'adresse du projet et la clé « publishable » sont faites pour être
/// embarquées dans l'application : elles ne donnent aucun droit par
/// elles-mêmes, tout est contrôlé côté serveur (voir `supabase/migrations/`).
/// Le mot de passe de la base et la clé « secret » n'ont rien à faire ici.
///
/// Pour viser un autre projet (test, préproduction) :
///
///     flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co \
///                 --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_...
abstract final class SupabaseConfig {
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://hxvcawxjvjhwleyylrrw.supabase.co',
  );

  static const String clePublique = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_QHB7Q2cgOpuoQcjEkAobVQ_kABj93Ov',
  );
}
