// Chargement des données du jeu pour les outils en ligne de commande.
import 'dart:convert';
import 'dart:io';

import 'package:balamo/models/donnees_jeu.dart';

const dossierDonnees = 'assets/donnees';

Map<String, dynamic> _lire(String nom) =>
    jsonDecode(File('$dossierDonnees/$nom.json').readAsStringSync())
        as Map<String, dynamic>;

/// Les données du jeu telles que l'application les voit : dictionnaire,
/// textes importés (`definitions.json`), fiches et, si [avecFormes], formes
/// conjuguées ou accordées (`formes.json`).
///
/// Un outil qui refait un de ces fichiers à chaque lancement doit le laisser
/// de côté, pour ne pas se juger lui-même « déjà fait ».
DonneesJeu chargerDonnees({bool avecFormes = true}) => DonneesJeu.fromJson(
      _lire('balamo'),
      _lire('mastergrid'),
      DonneesJeu.fusionnerComplements(_lire('definitions'), _lire('fiches')),
      avecFormes ? _lire('formes') : const {},
    );
