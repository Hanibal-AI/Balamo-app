// Importe les fiches remplies par le partenaire (mots-remplis.json : définition
// et étymologie en paragraphes) vers assets/donnees/fiches.json, au format des
// fiches du dictionnaire : une phrase, des étapes, « À retenir » et sources.
// Une entrée peut aussi porter `indice_origine`, la phrase de l'indice « Origine ».
// Le fichier produit est entièrement refait : relancer l'outil donne le même
// résultat.
//
//     dart run tool/importer_fiches.dart [fichier.json]
//
// Ensuite : `flutter test`.
import 'dart:convert';
import 'dart:io';

import 'package:balamo/models/donnees_jeu.dart';

import 'importer_definitions.dart' show erreurIndiceOrigine, motsDuJeu;

const _jsonParDefaut = 'docs/informations/mots-remplis.json';
const _dossier = 'assets/donnees';
const _sortie = '$_dossier/fiches.json';

/// Au-delà, les erreurs suivantes sont seulement comptées.
const _erreursAffichees = 20;

// Repères du texte du partenaire, un par paragraphe.
final RegExp _unePhrase = RegExp(r'^En une phrase\s*:\s*');
final RegExp _etape = RegExp(r'^Étape\s+(\d+)\s*[—:–-]\s*(.+)$');
const _marqueRetenir = '🧭';
final RegExp _marqueSources = RegExp(r'^Sources?\s*:?$');

/// Une ligne de source : « libellé : https://adresse ».
final RegExp _ligneSource = RegExp(r'^-\s+(.*?)\s*:\s*(https?://\S+)$');

/// Une puce de liste.
final RegExp _puce = RegExp(r'^-\s+');

/// Une analogie : « 🎮 Analogie : … », mise en gras comme dans le dictionnaire.
final RegExp _analogie = RegExp(r'^(\S+)\s+(Analogie|Allégorie)\s*:');

void main(List<String> arguments) {
  final source = File(arguments.isEmpty ? _jsonParDefaut : arguments.first);
  if (!source.existsSync()) {
    stderr.writeln('Fichier introuvable : ${source.path}');
    exitCode = 66;
    return;
  }

  Map<String, dynamic> lire(String nom) =>
      jsonDecode(File('$_dossier/$nom.json').readAsStringSync())
          as Map<String, dynamic>;
  final donnees = DonneesJeu.fromJson(lire('balamo'), lire('mastergrid'));

  final Import resultat;
  try {
    resultat = importerFiches(
      jsonDecode(source.readAsStringSync()) as Map<String, dynamic>,
      donnees,
    );
  } on FormatException catch (e) {
    stderr.writeln('${source.path} : ${e.message}');
    exitCode = 65;
    return;
  }

  File(_sortie).writeAsStringSync(jsonEncode(resultat.fiches));

  for (final erreur in resultat.erreurs.take(_erreursAffichees)) {
    stderr.writeln(erreur);
  }
  final autres = resultat.erreurs.length - _erreursAffichees;
  if (autres > 0) stderr.writeln('… et $autres autres erreurs.');

  stdout.writeln('$_sortie : ${resultat.fiches.length} mots importés, '
      '${resultat.dejaCouverts} déjà couverts par le dictionnaire, '
      '${resultat.erreurs.length} entrées refusées.');
  if (resultat.erreurs.isNotEmpty) exitCode = 65;
}

/// Résultat de la lecture du fichier.
typedef Import = ({
  /// Définition et fiche à ajouter, par jetons (« DEJA »).
  Map<String, Map<String, Object>> fiches,

  /// Une phrase par entrée refusée.
  List<String> erreurs,

  /// Entrées dont le dictionnaire dit déjà tout : rien n'est ajouté.
  int dejaCouverts,
});

/// Contrôle les [json] (`{"mots": [...]}`) et en tire les fiches à ajouter aux
/// [donnees]. Lève une [FormatException] si le fichier n'a pas de liste `mots`.
Import importerFiches(Map<String, dynamic> json, DonneesJeu donnees) {
  final entrees = json['mots'];
  if (entrees is! List) {
    throw const FormatException('la clé « mots » (une liste) est absente.');
  }

  final mots = motsDuJeu(donnees);
  final vus = <String>{};
  final fiches = <String, Map<String, Object>>{};
  final erreurs = <String>[];
  var dejaCouverts = 0;

  for (final (i, brut) in entrees.indexed) {
    final entree = brut as Map<String, dynamic>;
    final id = '${entree['id']}';
    void refuser(String raison) => erreurs.add('Entrée ${i + 1} ($id) : $raison');

    final attendu = mots[id];
    if (attendu == null) {
      refuser('id inconnu dans le jeu.');
    } else if (entree['mot'] != attendu.mot ||
        entree['categorie'] != attendu.categorie) {
      refuser('doit avoir le mot « ${attendu.mot} » '
          'et la catégorie ${attendu.categorie}.');
    } else if (!vus.add(id)) {
      refuser('id en double.');
    } else {
      final definition = '${entree['definition'] ?? ''}'.trim();
      final indice = '${entree['indice_origine'] ?? ''}'.trim();
      final erreurIndice =
          indice.isEmpty ? null : erreurIndiceOrigine(indice, attendu.mot);
      if (erreurIndice != null) {
        refuser(erreurIndice);
        continue;
      }
      final Map<String, Object> fiche;
      try {
        fiche = _fiche((entree['etymologie'] as List).cast<String>());
      } on FormatException catch (e) {
        refuser(e.message);
        continue;
      }
      // Le dictionnaire du jeu reste prioritaire : on ne garde que les manques.
      final ajout = <String, Object>{
        if (definition.isNotEmpty && !attendu.aDefinition)
          'definition': _proteger(definition),
        if (!attendu.aEtymologie) 'fiche': fiche,
        if (indice.isNotEmpty) 'indice_origine': _proteger(indice),
      };
      if (ajout.isEmpty) {
        dejaCouverts++;
      } else {
        fiches[id] = ajout;
      }
    }
  }
  return (fiches: fiches, erreurs: erreurs, dejaCouverts: dejaCouverts);
}

/// Range les paragraphes d'une étymologie dans les parties d'une fiche.
///
/// Les étapes sont facultatives : une forme conjuguée ou accordée (« Étymologie
/// de choisir, dont « choisi » est une forme ») renvoie à son lemme sans voyage.
///
/// Lève une [FormatException] s'il manque « En une phrase », « À retenir » ou
/// les sources.
Map<String, Object> _fiche(List<String> paragraphes) {
  var phrase = '';
  final intro = <String>[];
  final etapes = <({String titre, List<String> corps})>[];
  final retenir = <String>[];
  final sources = <String>[];
  var section = intro;

  for (final texte in paragraphes.map((p) => p.trim())) {
    final etape = _etape.firstMatch(texte);
    if (_unePhrase.hasMatch(texte)) {
      phrase = texte.replaceFirst(_unePhrase, '');
    } else if (etape != null) {
      final corps = <String>[];
      etapes.add((titre: 'Étape ${etape[1]} — ${etape[2]}', corps: corps));
      section = corps;
    } else if (texte.startsWith(_marqueRetenir)) {
      section = retenir;
    } else if (_marqueSources.hasMatch(texte)) {
      section = sources;
    } else if (texte.isNotEmpty) {
      section.add(texte);
    }
  }

  if (phrase.isEmpty) throw const FormatException('« En une phrase » manquant.');
  if (retenir.isEmpty) throw const FormatException('« À retenir » manquant.');
  if (sources.isEmpty) throw const FormatException('sources manquantes.');

  return {
    'en_une_phrase': _proteger(phrase),
    'origine': _blocs(intro),
    'a_retenir': _blocs(retenir),
    'sources': sources.map(_source).join('\n'),
    'etapes': [
      for (final e in etapes)
        {
          'titre': _proteger(e.titre),
          'texte': _blocs(e.corps, analogies: true),
        },
    ],
  };
}

/// Les étoiles du texte marquent des formes reconstituées (*apud), pas de
/// l'italique : on les échappe pour que le mini-markdown les laisse telles
/// quelles.
String _proteger(String texte) => texte.replaceAll('*', r'\*');

/// Met en gras le mot « Analogie » ou « Allégorie » en tête de paragraphe.
String _enGrasLAnalogie(String paragraphe) => paragraphe.replaceFirstMapped(
    _analogie, (m) => '${m[1]} **${m[2]} :**');

/// Joint des paragraphes : une ligne par puce, une ligne vide entre les
/// paragraphes et autour d'une liste.
String _blocs(List<String> paragraphes, {bool analogies = false}) {
  final sortie = StringBuffer();
  String? precedent;
  for (final p in paragraphes) {
    if (precedent != null) {
      final suitePuces = _puce.hasMatch(p) && _puce.hasMatch(precedent);
      sortie.write(suitePuces ? '\n' : '\n\n');
    }
    final protege = _proteger(p);
    sortie.write(analogies ? _enGrasLAnalogie(protege) : protege);
    precedent = p;
  }
  return sortie.toString();
}

/// « - CNRTL, « avec » : https://… » devient un lien cliquable.
String _source(String ligne) {
  final m = _ligneSource.firstMatch(ligne);
  if (m == null) return _proteger(ligne);
  final adresse = m[2]!.replaceAll(')', '%29');
  final libelle = _proteger(m[1]!).replaceAll('[', '(').replaceAll(']', ')');
  return '- [$libelle]($adresse)';
}
