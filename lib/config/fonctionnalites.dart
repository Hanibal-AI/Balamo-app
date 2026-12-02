/// Interrupteurs des fonctionnalités en cours de développement.
///
/// Chaque interrupteur est fixé à la compilation, par `--dart-define` :
///
///     flutter run --dart-define=INDICE_ORIGINE=true
///     flutter build appbundle --release --dart-define=INDICE_ORIGINE=true
///
/// Sans option, tout est désactivé : une version publiée n'expose jamais
/// une fonctionnalité inachevée par accident.
abstract final class Fonctionnalites {
  /// Indice « Origine » (niveaux 5 et plus) : bouton, prix et phrase d'origine.
  /// Tout le code de cet indice doit se brancher sur cet interrupteur.
  static const bool indiceOrigine =
      bool.fromEnvironment('INDICE_ORIGINE', defaultValue: false);
}
