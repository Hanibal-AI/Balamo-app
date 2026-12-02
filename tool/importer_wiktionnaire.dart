// Fabrique `assets/donnees/formes.json` à partir de ce que
// `tool/extraire_wiktionnaire.py` a tiré du dump du Wiktionnaire français : les
// **formes conjuguées ou accordées** (« giclait », « armilles », « dosée »…),
// dont la définition se déduit de leur lemme.
//
//     dart run tool/importer_wiktionnaire.dart extrait.jsonl
//         [--categories=C5] [--sortie=assets/donnees/formes.json]
//
// Avec `--lemmes`, l'outil fabrique à la place des lignes de CSV pour les mots
// « normaux » (définitions et étymologie du Wiktionnaire, indice d'origine
// vide) et les ajoute à `docs/tasks/definitions-remplies.csv`, sans toucher
// aux lignes déjà là. Ensuite : `dart run tool/importer_definitions.dart
// docs/tasks/definitions-remplies.csv`.
//
// On ne recopie pas la phrase de chaque forme (90 000 phrases pèseraient
// 16 Mo) : on garde le lemme et un numéro de description, et le jeu refait la
// phrase (`Forme.definition`). Le fichier est entièrement refait à chaque
// lancement. Un texte du dictionnaire, de `definitions.json` ou de
// `fiches.json` passe toujours avant lui.
//
// Ensuite : `flutter test`. Le contenu du Wiktionnaire est sous licence
// CC BY-SA 4.0 : voir docs/sources.md.
import 'dart:convert';
import 'dart:io';

import 'package:balamo/models/donnees_jeu.dart';
import 'package:balamo/models/mot.dart';

import 'chargement.dart';
import 'importer_definitions.dart' show enteteAvecOrigine, motsDuJeu;

const _sortieParDefaut = '$dossierDonnees/formes.json';
const _csvParDefaut = 'docs/tasks/definitions-remplies.csv';
const _bom = '\uFEFF';

/// Un lien du Wiktionnaire : `[[cible]]`, `[[cible#fr|texte]]`.
final RegExp _lien = RegExp(r'\[\[([^\]|#]+)(?:#[^\]|]*)?(?:\|([^\]]*))?\]\]');

/// L'autre façon d'écrire un lien : `{{lien|cible|fr}}`.
final RegExp _lienModele = RegExp(r'\{\{lien\|([^|}]+)\|fr[^}]*\}\}');

/// Un modèle du Wiktionnaire sans autre modèle dedans : `{{pron|…}}`.
final RegExp _modele = RegExp(r'\{\{[^{}]*\}\}');

/// Les mots qui relient la description au lemme : « … du verbe », « … de ».
final RegExp _liaisonFinale = RegExp(r"(\s+(du verbe|de|d'))+\s*$");

/// Un texte qui finit sur la liaison avant le lemme : « … de », « … du verbe ».
final RegExp _finitParLiaison = RegExp(r"(^|\s)(du verbe|de|d')\s*$");

/// Le début d'une ligne de définition : « # ».
final RegExp _debutDeLigne = RegExp(r'^#\s*');

void main(List<String> arguments) {
  final fichiers = arguments.where((a) => !a.startsWith('--')).toList();
  final options = {
    for (final a in arguments.where((a) => a.startsWith('--')))
      a.substring(2).split('=').first:
          a.contains('=') ? a.substring(a.indexOf('=') + 1) : '',
  };
  if (fichiers.length != 1) {
    stderr.writeln('Usage : dart run tool/importer_wiktionnaire.dart '
        'extrait.jsonl [--categories=C5] [--sortie=fichier.json]');
    exitCode = 64;
    return;
  }
  final extrait = File(fichiers.single);
  if (!extrait.existsSync()) {
    stderr.writeln('Fichier introuvable : ${extrait.path}');
    exitCode = 66;
    return;
  }

  final categories = options['categories']
      ?.split(',')
      .map((c) => c.trim().toUpperCase())
      .where((c) => c.isNotEmpty)
      .toSet();

  if (options.containsKey('lemmes')) {
    _ajouterLemmes(extrait, options['sortie'] ?? _csvParDefaut, categories);
    return;
  }

  // Sans les formes déjà importées : sinon elles se jugeraient « déjà faites ».
  final resultat = formesDepuisExtrait(
    extrait.readAsLinesSync(),
    chargerDonnees(avecFormes: false),
    categories: categories,
  );

  final sortie = File(options['sortie'] ?? _sortieParDefaut);
  sortie.writeAsStringSync(jsonEncode(formesEnJson(resultat.formes)));

  stdout.writeln('${sortie.path} : ${resultat.formes.length} formes '
      '(${sortie.lengthSync() ~/ 1024} Ko).');
  stdout.writeln('Non traités :');
  stdout.writeln('  ${resultat.mixtes} mots qui sont aussi un mot à part entière '
      '(à définir à la main ou par une autre source)');
  stdout.writeln('  ${resultat.illisibles} définitions de forme non reconnues');
  stdout.writeln('  ${resultat.absents} mots sans page dans l\'extrait');
}

void _ajouterLemmes(File extrait, String chemin, Set<String>? categories) {
  final sortie = File(chemin);
  final existantes = sortie.existsSync()
      ? sortie.readAsLinesSync().map((l) => l.replaceFirst(_bom, '')).toList()
      : <String>[enteteAvecOrigine];
  final resultat = lemmesDepuisExtrait(
    extrait.readAsLinesSync(),
    chargerDonnees(),
    dejaFaits: {for (final l in existantes.skip(1)) l.split('|').first},
    categories: categories,
  );
  sortie.writeAsStringSync(
      '$_bom${[...existantes, ...resultat.lignes].join('\n')}\n');
  stdout.writeln('${sortie.path} : ${resultat.lignes.length} mots ajoutés '
      '(${resultat.avecEtymologie} avec étymologie).');
  stdout.writeln('  ${resultat.sansDefinition} mots sans définition lisible, '
      '${resultat.absents} sans page dans l\'extrait.');
}

/// Ce que donne la lecture des lemmes.
typedef LemmesLus = ({
  List<String> lignes,
  int avecEtymologie,
  int sansDefinition,
  int absents,
});

/// Lignes de CSV pour les mots du jeu qui ont une page de lemme dans
/// l'extrait : leurs [definitions] réunies, et l'étymologie si le Wiktionnaire
/// en donne une. Les mots déjà dans [dejaFaits] sont laissés.
LemmesLus lemmesDepuisExtrait(
  Iterable<String> lignesJson,
  DonneesJeu donnees, {
  Set<String> dejaFaits = const {},
  Set<String>? categories,
}) {
  final pages = <String, Map<String, dynamic>>{};
  for (final ligne in lignesJson) {
    if (ligne.trim().isEmpty) continue;
    final page = jsonDecode(ligne) as Map<String, dynamic>;
    if (page['lemme'] == true) pages[page['titre'] as String] = page;
  }

  final lignes = <String>[];
  var avecEtymologie = 0, sansDefinition = 0, absents = 0;
  for (final MapEntry(key: id, value: mot) in motsDuJeu(donnees).entries) {
    if (mot.aEtymologie || dejaFaits.contains(id)) continue;
    if (categories != null && !categories.contains(mot.categorie)) continue;
    final page = pages[mot.mot];
    if (page == null) {
      absents++;
      continue;
    }
    final definitions = [
      for (final d in (page['definitions'] as List? ?? const []).cast<String>())
        if (d.trim().isNotEmpty) d.trim(),
    ];
    if (definitions.isEmpty) {
      sansDefinition++;
      continue;
    }
    final etymologie = nettoyerEtymologie(page['etymologie'] as String? ?? '');
    if (etymologie.isNotEmpty) avecEtymologie++;
    final definition = definitions.length == 1
        ? definitions.single
        : [for (var i = 0; i < definitions.length; i++) '${i + 1}. ${definitions[i]}']
            .join(' ');
    lignes.add('$id|${mot.mot}|${mot.categorie}|'
        '${_pourCsv(definition)}|${_pourCsv(etymologie)}|');
  }
  return (
    lignes: lignes,
    avecEtymologie: avecEtymologie,
    sansDefinition: sansDefinition,
    absents: absents,
  );
}

/// Une date seule (« XVe siècle », « 1254 », « ?e siècle ») au début d'une
/// étymologie ne dit rien de l'origine : on la retire.
final RegExp _dateEnTete = RegExp(r'^(?:(?:[IVXL]+|\?)e siècle|\d{3,4})\.?\s*');

/// Une étymologie réduite à une date, ou trop courte, devient vide.
String nettoyerEtymologie(String etymologie) {
  final texte = etymologie.trim().replaceFirst(_dateEnTete, '').trim();
  return texte.length < 8 ? '' : texte;
}

/// Le format du CSV interdit la barre `|` et le retour à la ligne.
String _pourCsv(String texte) =>
    texte.replaceAll('|', '/').replaceAll(RegExp(r'\s+'), ' ').trim();

/// Ce que donne la lecture de l'extrait.
typedef FormesLues = ({
  /// Les formes reconnues, par jetons (« GICLAIT »).
  Map<String, Forme> formes,

  /// Mots qui ont une page de forme et aussi une page de lemme : ni l'un ni
  /// l'autre n'est choisi à la place du joueur.
  int mixtes,

  /// Mots dont la ligne de définition n'a pas pu être lue.
  int illisibles,

  /// Mots à remplir qui n'ont aucune page (forme ou lemme) dans l'extrait.
  int absents,
});

/// Lit les [lignesJson] de l'extrait pour les mots du jeu qui n'ont pas
/// d'étymologie, et ne garde que les formes (jamais un lemme), dans les
/// [categories] demandées.
FormesLues formesDepuisExtrait(
  Iterable<String> lignesJson,
  DonneesJeu donnees, {
  Set<String>? categories,
}) {
  final pages = <String, Map<String, dynamic>>{};
  for (final ligne in lignesJson) {
    if (ligne.trim().isEmpty) continue;
    final page = jsonDecode(ligne) as Map<String, dynamic>;
    pages[page['titre'] as String] = page;
  }

  final formes = <String, Forme>{};
  var mixtes = 0, illisibles = 0, absents = 0;
  for (final MapEntry(key: id, value: mot) in motsDuJeu(donnees).entries) {
    if (mot.aEtymologie) continue;
    if (categories != null && !categories.contains(mot.categorie)) continue;

    final page = pages[mot.mot];
    if (page == null) {
      absents++;
      continue;
    }
    final flexions = (page['flexions'] as List).cast<String>();
    if (flexions.isEmpty) continue; // un lemme seul : pas notre sujet ici
    if (page['lemme'] == true) {
      mixtes++;
      continue;
    }
    final forme = analyserFlexions(flexions);
    if (forme == null) {
      illisibles++;
    } else {
      formes[id] = forme;
    }
  }
  return (formes: formes, mixtes: mixtes, illisibles: illisibles, absents: absents);
}

/// Le contenu de `formes.json` : un tableau des descriptions, puis pour chaque
/// forme ses lemmes suivis du numéro de leurs descriptions.
Map<String, Object> formesEnJson(Map<String, Forme> formes) {
  final numeros = <String, int>{};
  int numero(String description) =>
      numeros.putIfAbsent(description, () => numeros.length);
  final json = {
    for (final MapEntry(key: id, value: forme) in formes.entries)
      id: [
        for (final segment in forme.segments)
          [segment.lemme, ...segment.descriptions.map(numero)],
      ],
  };
  return {'descriptions': numeros.keys.toList(), 'formes': json};
}

/// Lit les lignes de définition d'une forme (`# ''Pluriel de'' [[armille]].`).
///
/// Une ligne par sens, regroupés par lemme. Retourne `null` si une ligne n'a
/// pas de lemme (aucun lien), pour ne rien inventer.
Forme? analyserFlexions(List<String> lignes) {
  // Description(s) de chaque lemme, dans l'ordre d'apparition.
  final parLemme = <String, List<String>>{};
  for (final brut in lignes) {
    final ligne = brut.replaceAllMapped(_lienModele, (m) => '[[${m[1]}]]');
    final liens = _lien.allMatches(ligne).toList();
    if (liens.isEmpty) return null;
    final lienDuLemme = _lienDuLemme(ligne, liens);
    final lemme = _texte(lienDuLemme[1]!);
    final avant = _texte(ligne.substring(0, lienDuLemme.start))
        .replaceFirst(_debutDeLigne, '')
        .replaceFirst(_liaisonFinale, '')
        .trim();
    final description = avant.isEmpty
        ? ''
        : '${avant[0].toLowerCase()}${avant.substring(1)}'
            .replaceFirst(RegExp(r'[.:]+$'), '');
    final descriptions = parLemme.putIfAbsent(lemme, () => []);
    if (description.isNotEmpty && !descriptions.contains(description)) {
      descriptions.add(description);
    }
  }
  if (parLemme.isEmpty) return null;
  return Forme([
    for (final MapEntry(key: lemme, value: descriptions) in parLemme.entries)
      (lemme: lemme, descriptions: descriptions),
  ]);
}

/// Le lien qui désigne le lemme : le premier précédé de « de », « d' » ou
/// « du verbe » (« Pluriel de [[armille]] »). Les autres liens sont des
/// précisions (« … employé devant [[h muet]] »). À défaut, le premier lien.
RegExpMatch _lienDuLemme(String ligne, List<RegExpMatch> liens) {
  for (final lien in liens) {
    final avant = _texte(ligne.substring(0, lien.start));
    if (_finitParLiaison.hasMatch(avant)) return lien;
  }
  return liens.first;
}

/// Du wikitexte au texte brut : liens, modèles et gras ou italique retirés.
String _texte(String wikitexte) {
  var texte = wikitexte.replaceAllMapped(_lien, (m) => m[2] ?? m[1]!);
  String avant;
  do {
    avant = texte;
    texte = texte.replaceAll(_modele, '');
  } while (texte != avant);
  return texte
      .replaceAll("'''", '')
      .replaceAll("''", '')
      .replaceAll('’', "'")
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}
