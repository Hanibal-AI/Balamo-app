import 'mot.dart';
import 'niveau.dart';
import 'tuiles.dart';

/// Un mot proposé en jeu : ses jetons et les anagrammes à retrouver.
class EntreePartie {
  const EntreePartie({
    required this.tuiles,
    required this.anagrammes,
    this.degre = 1,
    this.formes = const [],
  });

  /// Les lettres du mot, en capitales sans accents (ex. « TROUPE »).
  final String tuiles;

  /// Anagrammes acceptées (vide = mot piège).
  final List<String> anagrammes;

  /// Rareté du mot et de sa forme, de 1 (C1, courant) à 5 (C5, très rare).
  final int degre;

  /// Orthographes accentuées : le mot, puis ses anagrammes dans l'ordre.
  final List<String> formes;

  bool get estPiege => anagrammes.isEmpty;

  /// Le mot tel qu'on l'écrit (ex. « déjà » pour les jetons « DEJA »).
  String get forme => formes.isEmpty ? tuiles.toLowerCase() : formes.first;

  /// Deux mots de même clé sont anagrammes l'un de l'autre.
  String get cleAnagramme => (tuiles.split('')..sort()).join();

  /// Une ligne du fichier de mots : le mot, puis ses anagrammes, accentués.
  factory EntreePartie.depuisFormes(int degre, List<String> formes) {
    final jetons = formes.map(enTuiles).toList(growable: false);
    return EntreePartie(
      tuiles: jetons.first,
      anagrammes: jetons.sublist(1),
      degre: degre,
      formes: formes,
    );
  }
}

/// Une lecture possible d'une orthographe : la forme accentuée et son mot.
class Lecture {
  const Lecture({required this.forme, required this.note});

  final String forme;
  final String note;

  factory Lecture.fromJson(Map<String, dynamic> j) => Lecture(
        forme: (j['forme'] ?? '') as String,
        note: (j['note'] ?? '') as String,
      );
}

/// Un sens affiché dans la révélation : titre, rattachement et entrée.
class SensRevele {
  const SensRevele({required this.titre, required this.formeDe, required this.mot});

  /// Forme affichée en titre (forme conjuguée/accordée, sinon le lemme).
  final String titre;

  /// Lemme de rattachement quand le titre est une forme fléchie, sinon `null`.
  final String? formeDe;

  final Mot mot;
}

/// Toutes les données du jeu : le dictionnaire (`assets/donnees/balamo.json`),
/// les mots des dix niveaux (`mastergrid.json`) et les textes importés
/// (`definitions.json`).
class DonneesJeu {
  DonneesJeu({
    required this.genere,
    required this.mots,
    required this.orthographes,
    required this.partie,
    this.complements = const {},
    this.formes = const {},
  });

  /// Date de génération du fichier de données.
  final String genere;

  /// Entrées de dictionnaire, par clé de note.
  final Map<String, Mot> mots;

  /// Lectures possibles de chaque orthographe en capitales.
  final Map<String, List<Lecture>> orthographes;

  /// Les mots jouables.
  final List<EntreePartie> partie;

  /// Textes importés (`assets/donnees/definitions.json`), par orthographe.
  final Map<String, Complement> complements;

  /// Formes conjuguées ou accordées (`assets/donnees/formes.json`), par
  /// orthographe. Un texte importé ou le dictionnaire passe avant elles.
  final Map<String, Forme> formes;

  /// La phrase de l'indice « Origine » d'une orthographe, si elle est connue.
  String? indiceOrigine(String orthographe) {
    final phrase = complements[orthographe]?.indiceOrigine ?? '';
    return phrase.isEmpty ? null : phrase;
  }

  /// L'entrée de dictionnaire du mot proposé, s'il en a une.
  Mot? motDe(EntreePartie entree) {
    for (final sens in sensDe(entree.tuiles)) {
      return sens.mot;
    }
    return null;
  }

  late final Map<String, String> _formes = {
    for (final entree in partie)
      if (entree.formes.isNotEmpty)
        for (final (i, tuiles) in [entree.tuiles, ...entree.anagrammes].indexed)
          tuiles: entree.formes[i],
  };

  /// Orthographe accentuée d'un jeu de jetons.
  String formeDe(String orthographe) =>
      _formes[orthographe] ?? orthographe.toLowerCase();

  /// Les mots que le [niveau] peut proposer.
  List<EntreePartie> lot(Niveau niveau) => partie
      .where((p) => niveau.admet(
            lettres: p.tuiles.length,
            degre: p.degre,
            anagrammes: p.anagrammes.length,
          ))
      .toList();

  /// Les sens à afficher pour une orthographe (un par mot du dictionnaire).
  List<SensRevele> sensDe(String orthographe) {
    final lectures = orthographes[orthographe] ?? const <Lecture>[];
    final vues = <String>{};
    final sens = <SensRevele>[];
    for (final lecture in lectures) {
      if (!vues.add(lecture.note)) continue;
      final mot = mots[lecture.note];
      if (mot == null) continue;
      final formes = lectures
          .where((l) => l.note == lecture.note)
          .map((l) => l.forme)
          .where((f) => f != mot.lemme);
      final forme = formes.isEmpty ? null : formes.first;
      sens.add(SensRevele(
        titre: forme ?? mot.lemme,
        formeDe: forme == null ? null : mot.lemme,
        mot: mot,
      ));
    }
    final complement = complements[orthographe] ?? formes[orthographe]?.complement;
    if (complement == null) return sens;
    if (sens.isEmpty) {
      final forme = formeDe(orthographe);
      return [
        SensRevele(
          titre: forme,
          formeDe: null,
          mot: Mot.vide(forme).completePar(complement),
        ),
      ];
    }
    // Le complément ne sert qu'au premier sens, et seulement pour ses manques.
    final premier = sens.first;
    sens[0] = SensRevele(
      titre: premier.titre,
      formeDe: premier.formeDe,
      mot: premier.mot.completePar(complement),
    );
    return sens;
  }

  /// Réunit les textes importés du CSV et les fiches complètes. Pour un même
  /// mot, la fiche l'emporte sur la phrase du CSV ; la définition du CSV est
  /// gardée si la fiche n'en a pas.
  static Map<String, dynamic> fusionnerComplements(
    Map<String, dynamic> definitions,
    Map<String, dynamic> fiches,
  ) =>
      {
        ...definitions,
        for (final MapEntry(key: id, value: fiche) in fiches.entries)
          id: {
            ...?definitions[id] as Map<String, dynamic>?,
            ...fiche as Map<String, dynamic>,
          },
      };

  factory DonneesJeu.fromJson(
    Map<String, dynamic> j,
    Map<String, dynamic> grille, [
    Map<String, dynamic> complements = const {},
    Map<String, dynamic> formes = const {},
  ]) =>
      DonneesJeu(
        formes: _lireFormes(formes),
        complements: complements.map(
          (cle, v) =>
              MapEntry(cle, Complement.fromJson(v as Map<String, dynamic>)),
        ),
        genere: (j['genere'] ?? '') as String,
        mots: (j['mots'] as Map<String, dynamic>).map(
          (cle, v) => MapEntry(cle, Mot.fromJson(v as Map<String, dynamic>)),
        ),
        orthographes: (j['orthographes'] as Map<String, dynamic>).map(
          (cle, v) => MapEntry(
            cle,
            (v as List)
                .map((l) => Lecture.fromJson(l as Map<String, dynamic>))
                .toList(growable: false),
          ),
        ),
        partie: [
          for (final MapEntry(key: degre, value: lignes)
              in (grille['degres'] as Map<String, dynamic>).entries)
            for (final ligne in lignes as List)
              EntreePartie.depuisFormes(
                int.parse(degre),
                (ligne as List).cast<String>(),
              ),
        ],
      );
}

/// Lit `formes.json` : `{"descriptions": [...], "formes": {"GICLAIT": [["gicler", 3]]}}`.
Map<String, Forme> _lireFormes(Map<String, dynamic> json) {
  final descriptions = ((json['descriptions'] ?? const []) as List).cast<String>();
  final formes = (json['formes'] ?? const <String, dynamic>{}) as Map<String, dynamic>;
  return formes.map(
    (id, segments) => MapEntry(id, Forme.fromJson(segments as List, descriptions)),
  );
}
