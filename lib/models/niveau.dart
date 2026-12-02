import 'dart:math';

/// Les deux familles de niveaux proposées à l'accueil.
enum Categorie {
  entrainement('Entraînement'),
  competition('Compétition');

  const Categorie(this.libelle);

  final String libelle;
}

/// Les paliers de difficulté, qui regroupent les niveaux.
enum Palier {
  facile('Facile'),
  intermediaire('Intermédiaire'),
  difficile('Difficile'),
  hard('Hard');

  const Palier(this.libelle);

  final String libelle;
}

/// Les dix niveaux et leurs réglages : la « Mastergrid ».
///
/// Pour ajuster un niveau (multiplicateur, chrono, indices…), il suffit de
/// modifier les valeurs ci-dessous : toute l'application s'y adapte. Chaque mot
/// de `assets/donnees/mastergrid.json` est proposé aux niveaux qui l'admettent
/// (voir [Niveau.admet]). Après avoir élargi un critère, relancer
/// `dart run tool/importer_mastergrid.dart`.
enum Niveau {
  n1(1, 'Premiers pas', Categorie.entrainement, Palier.facile,
      lettresMin: 3,
      lettresMax: 5,
      partDegres: {1: 100},
      anagrammesMax: 1,
      partPieges: 0,
      multiplicateur: 1,
      demandeCombien: false,
      prixIndices: [5]),
  n2(2, 'Premiers pièges', Categorie.entrainement, Palier.facile,
      lettresMin: 3,
      lettresMax: 5,
      partDegres: {1: 10, 2: 90},
      anagrammesMax: 2,
      partPieges: 0.25,
      multiplicateur: 1,
      demandeCombien: false,
      prixIndices: [5]),
  n3(3, 'Championship I', Categorie.competition, Palier.facile,
      lettresMin: 3,
      lettresMax: 5,
      partDegres: {1: 2, 2: 98},
      anagrammesMax: 2,
      partPieges: 0.25,
      multiplicateur: 1,
      demandeCombien: false,
      prixIndices: [5],
      pariSecondes: 10,
      chronoSecondes: 90),
  n4(4, 'Combien ?', Categorie.entrainement, Palier.intermediaire,
      lettresMin: 5,
      lettresMax: 6,
      partDegres: {1: 30, 2: 70},
      anagrammesMax: 3,
      partPieges: 0.25,
      multiplicateur: 2,
      indicesMax: 3,
      prixIndices: [10, 15, 20],
      gainNon: 50,
      pariSecondes: 10),
  n5(5, "L'indice se paie", Categorie.entrainement, Palier.intermediaire,
      lettresMin: 5,
      lettresMax: 7,
      partDegres: {1: 10, 2: 40, 3: 50},
      anagrammesMax: 3,
      partPieges: 0.25,
      multiplicateur: 2,
      indicesMax: 3,
      prixIndices: [20, 30, 40],
      gainNon: 50,
      pariSecondes: 10),
  n6(6, 'Championship II', Categorie.competition, Palier.intermediaire,
      lettresMin: 5,
      lettresMax: 7,
      partDegres: {2: 50, 3: 50},
      anagrammesMax: 3,
      partPieges: 0.25,
      multiplicateur: 2,
      indicesMax: 3,
      prixIndices: [20, 30, 40],
      gainNon: 50,
      pariSecondes: 10,
      chronoSecondes: 90),
  n7(7, 'Grand format', Categorie.entrainement, Palier.difficile,
      lettresMin: 5,
      lettresMax: 8,
      partDegres: {3: 50, 4: 50},
      anagrammesMax: 3,
      partPieges: 0.25,
      multiplicateur: 3,
      indicesMax: 2,
      prixIndices: [45, 65],
      gainNon: 50,
      pariSecondes: 10,
      coupSur: true),
  n8(8, 'Très grand format', Categorie.entrainement, Palier.difficile,
      lettresMin: 5,
      lettresMax: 10,
      partDegres: {3: 40, 4: 60},
      anagrammesMax: 3,
      partPieges: 0.375,
      multiplicateur: 4,
      indicesMax: 2,
      prixIndices: [60, 85],
      pariSecondes: 10,
      coupSur: true),
  n9(9, 'Championship III', Categorie.competition, Palier.difficile,
      lettresMin: 5,
      lettresMax: 10,
      partDegres: {4: 70, 5: 30},
      anagrammesMax: 3,
      partPieges: 0.375,
      multiplicateur: 4,
      indicesMax: 2,
      prixIndices: [60, 85],
      pariSecondes: 8,
      chronoSecondes: 75,
      coupSur: true,
      objectifPourcent: 60),
  n10(10, 'Battle royale extrême', Categorie.competition, Palier.hard,
      lettresMin: 8,
      lettresMax: 11,
      partDegres: {4: 60, 5: 40},
      anagrammesMax: 3,
      partPieges: 0.375,
      multiplicateur: 5,
      indicesMax: 1,
      prixIndices: [100],
      pariSecondes: 8,
      chronoSecondes: 60,
      coupSur: true,
      objectifPourcent: 60);

  const Niveau(
    this.numero,
    this.titre,
    this.categorie,
    this.palier, {
    required this.lettresMin,
    required this.lettresMax,
    required this.partDegres,
    required this.anagrammesMax,
    required this.partPieges,
    required this.multiplicateur,
    required this.prixIndices,
    this.demandeCombien = true,
    this.gainNon = 30,
    this.indicesMax,
    this.pariSecondes = 0,
    this.chronoSecondes = 0,
    this.coupSur = false,
    this.objectifPourcent = 50,
  });

  final int numero;
  final String titre;
  final Categorie categorie;
  final Palier palier;

  final int lettresMin;
  final int lettresMax;

  /// Degrés de mots admis (1 = C1 … 5 = C5) et part de chacun, en pourcentage,
  /// dans le tirage des mots à anagrammes. Reproduit le degré moyen de la
  /// Mastergrid.
  final Map<int, int> partDegres;

  /// Nombre maximal d'anagrammes à trouver pour un mot.
  final int anagrammesMax;

  /// Chance qu'un mot de la partie soit un piège (sans anagramme). Chaque mot
  /// est tiré à part, sans quota : le joueur ne peut pas compter les pièges.
  final double partPieges;

  /// Tous les points du barème sont multipliés par cette valeur.
  final int multiplicateur;

  /// Prix des indices successifs d'un même mot, en points finaux (non
  /// multipliés). Le dernier prix vaut pour les indices suivants.
  final List<int> prixIndices;

  /// Points d'un bon « non » (ou « 0 ») sur un piège, avant multiplicateur.
  final int gainNon;

  /// Secondes pour parier (0 = le joueur parie quand il veut). Passé ce délai,
  /// le pari est non joué : 0 point, et la recherche commence.
  final int pariSecondes;

  /// Le jeton « Coup sûr » (un par partie) double un pari juste.
  final bool coupSur;

  /// Après un pari « oui », demande-t-on aussi le nombre d'anagrammes ?
  final bool demandeCombien;

  /// Indices autorisés par mot (`null` = toutes les lettres sauf la dernière).
  final int? indicesMax;

  /// Durée de la recherche en secondes (0 = pas de chrono).
  final int chronoSecondes;

  /// Part du score maximal à atteindre pour débloquer le niveau suivant.
  final int objectifPourcent;

  bool get aChrono => chronoSecondes > 0;

  /// Les parties de ce niveau entrent-elles au classement ? Seule la
  /// Compétition y entre : son chrono rend les scores comparables. Les
  /// plafonds de score acceptés par le serveur sont dans
  /// `supabase/migrations/`.
  bool get estClasse => categorie == Categorie.competition;
  bool get aChronoPari => pariSecondes > 0;

  /// Prix de l'indice numéro [rang] du mot (0 = le premier).
  int prixIndice(int rang) => prixIndices[min(rang, prixIndices.length - 1)];

  /// Le piège existe-t-il à ce niveau ?
  bool get aDesPieges => partPieges > 0;

  /// Par exemple « Compétition facile ».
  String get famille => '${categorie.libelle} ${palier.libelle.toLowerCase()}';

  /// Un mot de [lettres] lettres, de degré [degre], avec [anagrammes] réponses
  /// (0 = piège) peut-il être proposé à ce niveau ?
  bool admet({required int lettres, required int degre, required int anagrammes}) =>
      lettres >= lettresMin &&
      lettres <= lettresMax &&
      partDegres.containsKey(degre) &&
      (anagrammes == 0 ? aDesPieges : anagrammes <= anagrammesMax);

  /// Les niveaux qui ont un classement.
  static List<Niveau> get classes =>
      values.where((n) => n.estClasse).toList(growable: false);

  static Niveau depuisNumero(int numero) =>
      Niveau.values.firstWhere((n) => n.numero == numero);
}
