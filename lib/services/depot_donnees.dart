import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/donnees_jeu.dart';

/// Charge les données du jeu embarquées dans l'application.
abstract final class DepotDonnees {
  /// Le dictionnaire : définitions et étymologies.
  static const String chemin = 'assets/donnees/balamo.json';

  /// Les mots des dix niveaux (voir `tool/importer_mastergrid.dart`).
  static const String cheminGrille = 'assets/donnees/mastergrid.json';

  /// Définitions et étymologies importées (voir
  /// `tool/importer_definitions.dart`).
  static const String cheminDefinitions = 'assets/donnees/definitions.json';

  /// Fiches étymologiques complètes importées (voir
  /// `tool/importer_fiches.dart`).
  static const String cheminFiches = 'assets/donnees/fiches.json';

  /// Réunit les textes importés du CSV et les fiches complètes. Pour un même
  /// mot, la fiche l'emporte sur la phrase du CSV ; la définition du CSV est
  /// gardée si la fiche n'en a pas.
  static Map<String, dynamic> fusionner(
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

  static Future<DonneesJeu> charger({AssetBundle? bundle}) async {
    final source = bundle ?? rootBundle;
    final bruts = (
      await source.loadString(chemin),
      await source.loadString(cheminGrille),
      await source.loadString(cheminDefinitions),
      await source.loadString(cheminFiches),
    );
    // Le dictionnaire pèse ~600 Ko : on le décode hors du fil d'interface.
    return compute(_decoder, bruts);
  }
}

DonneesJeu _decoder((String, String, String, String) bruts) =>
    DonneesJeu.fromJson(
      jsonDecode(bruts.$1) as Map<String, dynamic>,
      jsonDecode(bruts.$2) as Map<String, dynamic>,
      DepotDonnees.fusionner(
        jsonDecode(bruts.$3) as Map<String, dynamic>,
        jsonDecode(bruts.$4) as Map<String, dynamic>,
      ),
    );
