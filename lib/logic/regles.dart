import '../models/niveau.dart';

/// Règles chiffrées du jeu : barème, coût des indices, valeur des jetons.
///
/// C'est LE fichier à modifier pour rééquilibrer le jeu. Tous les points sont
/// des valeurs « de base », multipliées par le multiplicateur du niveau. Ce qui
/// change d'un niveau à l'autre (indices, chrono, pièges…) est réglé dans
/// `lib/models/niveau.dart`.
abstract final class Regles {
  /// Bon pari « oui » sur un mot qui a des anagrammes (existence seule).
  static const int pointsBonPari = 10;

  /// Bon nombre exact d'anagrammes : remplace [pointsBonPari], il ne s'y
  /// ajoute pas. Le gain d'un bon « non » sur un piège est réglé par niveau
  /// (`Niveau.gainNon`).
  static const int pointsBonNombre = 30;

  /// Chaque anagramme trouvée.
  static const int pointsAnagramme = 15;

  /// Bonus quand toutes les anagrammes du mot sont trouvées.
  static const int pointsToutesTrouvees = 10;

  /// Choix proposés à la question « Combien ? » : 1, 2, puis 3 « ou plus ».
  /// (« 0 » est le « non » du pari.)
  static const int nombreMax = 3;

  /// Facteur du jeton « Coup sûr » sur un pari juste.
  static const int facteurCoupSur = 2;

  /// Bonus de vitesse (niveaux à chrono) : part du gain net du mot, selon le
  /// tiers du chrono dans lequel le mot est terminé.
  static const double bonusEclair = 0.30;
  static const double bonusRapide = 0.15;

  /// Fin du premier tiers (« Éclair ») et des deux premiers tiers (« Rapide »)
  /// du chrono, en part de sa durée.
  static const double finEclair = 1 / 3;
  static const double finRapide = 2 / 3;

  /// Parts du score maximal qui donnent la 2e et la 3e étoile (la 1re est le
  /// seuil du niveau, `Niveau.objectifPourcent`).
  static const int pourcentDeuxEtoiles = 75;
  static const int pourcentTroisEtoiles = 90;

  /// Nombre de mots (donc de manches) d'une partie.
  static const int motsParPartie = 5;

  /// Délai avant que les jetons d'un mot trouvé retournent au chevalet.
  static const Duration delaiRetourJetons = Duration(milliseconds: 900);

  /// En dessous de ce nombre de secondes, le chrono passe en rouge.
  static const int secondesUrgence = 15;

  /// Nombre de dernières secondes marquées par un « tic » sonore.
  static const int secondesTic = 10;

  /// Valeur inscrite sur chaque jeton (décorative, comme au Scrabble).
  static const Map<String, int> valeursLettres = {
    'A': 1, 'B': 3, 'C': 3, 'D': 2, 'E': 1, 'F': 4, 'G': 2, 'H': 4, 'I': 1,
    'J': 8, 'K': 10, 'L': 1, 'M': 2, 'N': 1, 'O': 1, 'P': 3, 'Q': 8, 'R': 1,
    'S': 1, 'T': 1, 'U': 1, 'V': 4, 'W': 10, 'X': 10, 'Y': 10, 'Z': 10,
  };

  /// Meilleur score possible, sans indice ni bonus de vitesse, sur un mot à
  /// [anagrammes] réponses (0 = piège), avant multiplicateur.
  static int pointsMaximum(int anagrammes, Niveau niveau) => anagrammes == 0
      ? niveau.gainNon
      : (niveau.demandeCombien ? pointsBonNombre : pointsBonPari) +
          anagrammes * pointsAnagramme +
          pointsToutesTrouvees;

  /// Bonus de vitesse en part du gain net, pour un mot terminé en [ecoule]
  /// sur un chrono de [chrono].
  static double partBonusVitesse(Duration ecoule, Duration chrono) {
    final part = ecoule.inMilliseconds / chrono.inMilliseconds;
    if (part <= finEclair) return bonusEclair;
    if (part <= finRapide) return bonusRapide;
    return 0;
  }

  /// Le nombre parié correspond-il au nombre réel d'anagrammes ?
  static bool nombreJuste(int? parie, int reel) =>
      parie != null &&
      (parie == reel || (parie == nombreMax && reel >= nombreMax));
}
