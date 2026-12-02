import '../models/niveau.dart';

/// Les deux classements : le championnat de la semaine (remis à zéro chaque
/// lundi) et les records de tous les temps.
enum Periode {
  semaine('Cette semaine', 'semaine'),
  records('Records', 'records');

  const Periode(this.libelle, this.codeServeur);

  final String libelle;

  /// Valeur attendue par la fonction SQL `classement`.
  final String codeServeur;
}

/// Une ligne d'un classement.
class LigneClassement {
  const LigneClassement({
    required this.rang,
    required this.pseudo,
    required this.score,
    required this.estMoi,
  });

  final int rang;
  final String pseudo;
  final int score;

  /// Cette ligne est celle du joueur de cet appareil.
  final bool estMoi;
}

/// Le classement est inaccessible ou a refusé la demande. Le [message] est
/// destiné au joueur.
class ErreurClassement implements Exception {
  const ErreurClassement(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Le pseudo demandé est déjà porté par un autre joueur.
class PseudoPris extends ErreurClassement {
  const PseudoPris() : super('Ce pseudo est déjà pris.');
}

/// Le pseudo ne respecte pas le format attendu.
class PseudoInvalide extends ErreurClassement {
  const PseudoInvalide() : super(Classement.aideFormatPseudo);
}

/// Ce que l'application demande au classement en ligne. L'implémentation
/// réelle parle à Supabase ; les tests en fournissent une en mémoire.
abstract class Classement {
  /// Format d'un pseudo, à afficher au joueur.
  static const String aideFormatPseudo =
      '3 à 16 caractères : lettres, chiffres, « _ » ou « - ».';

  /// Forme d'un pseudo valide (même règle que la contrainte SQL
  /// `pseudo_valide`) : « Zoé » et « Jean-Luc_7 » passent, « ab » et « a b »
  /// non.
  static final RegExp formatPseudo = RegExp(r'^[A-Za-z0-9À-ÿ_-]{3,16}$');

  /// Le pseudo du joueur ; le serveur lui en attribue un au premier appel.
  Future<String> monPseudo();

  /// Change le pseudo ; lève [PseudoPris] ou [PseudoInvalide].
  Future<String> changerPseudo(String pseudo);

  /// Enregistre une partie terminée d'un niveau classé.
  Future<void> envoyerScore({
    required Niveau niveau,
    required int score,
    required int etoiles,
  });

  /// Les premiers du classement d'un niveau, plus la ligne du joueur s'il est
  /// classé plus bas.
  Future<List<LigneClassement>> lire(Niveau niveau, Periode periode);

  /// Efface le compte du joueur, son pseudo et toutes ses parties.
  Future<void> supprimerCompte();
}

/// Classement absent : l'application reste jouable sans connexion au serveur.
class ClassementIndisponible implements Classement {
  const ClassementIndisponible();

  static const ErreurClassement _erreur = ErreurClassement(
    'Le classement est indisponible pour le moment.',
  );

  @override
  Future<String> monPseudo() => Future.error(_erreur);

  @override
  Future<String> changerPseudo(String pseudo) => Future.error(_erreur);

  @override
  Future<void> envoyerScore({
    required Niveau niveau,
    required int score,
    required int etoiles,
  }) => Future.error(_erreur);

  @override
  Future<List<LigneClassement>> lire(Niveau niveau, Periode periode) =>
      Future.error(_erreur);

  @override
  Future<void> supprimerCompte() => Future.error(_erreur);
}
