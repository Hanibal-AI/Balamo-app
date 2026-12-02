// Exporte en CSV ce qu'il reste à remplir, selon l'état actuel du jeu :
// dictionnaire, `definitions.json` et `fiches.json` compris. Le fichier
// s'ouvre et se remplit comme `docs/tasks/mots-sans-definition.csv` (voir
// docs/tasks/LISEZMOI.md) et se réimporte tel quel.
//
//     dart run tool/exporter_a_remplir.dart [--categories=C1,C2]
//         [--limite=500] [--saut=0] [--sortie=docs/tasks/a-remplir.csv]
//
// - `--categories` : ne garder que ces degrés (par défaut tous).
// - `--limite` et `--saut` : un lot de `limite` lignes après `saut` lignes.
// - Un mot qui a déjà sa définition la garde dans la colonne `definition` ;
//   un mot qui a déjà son étymologie n'est pas exporté.
import 'dart:convert';
import 'dart:io';

import 'package:balamo/models/donnees_jeu.dart';

import 'importer_definitions.dart' show enteteAvecOrigine, motsDuJeu;

const _dossier = 'assets/donnees';
const _sortieParDefaut = 'docs/tasks/a-remplir.csv';

/// Marque d'ordre des octets : Excel et LibreOffice reconnaissent l'UTF-8.
const _bom = '﻿';

void main(List<String> arguments) {
  final options = {
    for (final a in arguments.where((a) => a.startsWith('--')))
      a.substring(2).split('=').first:
          a.contains('=') ? a.substring(a.indexOf('=') + 1) : '',
  };
  final inconnues = options.keys.toSet().difference(
      {'categories', 'limite', 'saut', 'sortie'});
  if (inconnues.isNotEmpty) {
    stderr.writeln('Option inconnue : ${inconnues.join(', ')}.');
    exitCode = 64;
    return;
  }

  Map<String, dynamic> lire(String nom) =>
      jsonDecode(File('$_dossier/$nom.json').readAsStringSync())
          as Map<String, dynamic>;
  final donnees = DonneesJeu.fromJson(
    lire('balamo'),
    lire('mastergrid'),
    DonneesJeu.fusionnerComplements(lire('definitions'), lire('fiches')),
  );

  final categories = options['categories']
      ?.split(',')
      .map((c) => c.trim().toUpperCase())
      .where((c) => c.isNotEmpty)
      .toSet();
  final lignes = exporterARemplir(
    donnees,
    categories: categories,
    saut: int.tryParse(options['saut'] ?? '') ?? 0,
    limite: int.tryParse(options['limite'] ?? ''),
  );

  final sortie = File(options['sortie'] ?? _sortieParDefaut);
  sortie.writeAsStringSync('$_bom${lignes.join('\n')}\n');

  final parCategorie = <String, int>{};
  for (final ligne in lignes.skip(1)) {
    parCategorie.update(ligne.split('|')[2], (n) => n + 1, ifAbsent: () => 1);
  }
  stdout.writeln('${sortie.path} : ${lignes.length - 1} mots à remplir.');
  for (final MapEntry(key: categorie, value: nombre) in parCategorie.entries) {
    stdout.writeln('  $categorie : $nombre');
  }
}

/// L'en-tête, puis une ligne par mot ou anagramme du jeu qui n'a pas encore
/// d'étymologie, dans l'ordre de la Mastergrid. Le mot qui a déjà une
/// définition la garde ; la colonne `indice_origine` est toujours vide.
List<String> exporterARemplir(
  DonneesJeu donnees, {
  Set<String>? categories,
  int saut = 0,
  int? limite,
}) {
  final lignes = <String>[];
  for (final MapEntry(key: id, value: mot) in motsDuJeu(donnees).entries) {
    if (mot.aEtymologie) continue;
    if (categories != null && !categories.contains(mot.categorie)) continue;
    final definition = mot.aDefinition ? _definitionDe(donnees, id) : '';
    lignes.add('$id|${_nettoyer(mot.mot)}|${mot.categorie}|$definition||');
  }
  final fin = limite == null ? lignes.length : saut + limite;
  return [
    enteteAvecOrigine,
    ...lignes.skip(saut).take(fin - saut),
  ];
}

/// La première définition connue de cette orthographe.
String _definitionDe(DonneesJeu donnees, String id) {
  for (final sens in donnees.sensDe(id)) {
    if (sens.mot.definition.isNotEmpty) return _nettoyer(sens.mot.definition);
  }
  return '';
}

/// Le format du CSV interdit la barre `|` et le retour à la ligne.
String _nettoyer(String texte) =>
    texte.replaceAll('|', '/').replaceAll(RegExp(r'\s*\n\s*'), ' ').trim();
