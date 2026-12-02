import 'dart:convert';

import 'package:balamo/models/donnees_jeu.dart';
import 'package:balamo/models/mot.dart';
import 'package:flutter_test/flutter_test.dart';

import '../tool/importer_wiktionnaire.dart';
import '../tool/importer_definitions.dart' show enteteAvecOrigine, importer;
import 'aides.dart';

/// Trois mots à remplir (GICLAIT, ARMILLES, CAVE) et un déjà complet (AVEC).
DonneesJeu _donnees() => DonneesDeTest(
      genere: 'test',
      mots: {
        'Avec': Mot.vide('avec').completePar(const Complement(
            definition: 'En compagnie de.', etymologie: 'Du latin.')),
      },
      orthographes: {
        'AVEC': [const Lecture(forme: 'avec', note: 'Avec')],
      },
      partie: [
        EntreePartie.depuisFormes(5, ['giclait', 'avec']),
        EntreePartie.depuisFormes(5, ['armilles', 'cave']),
      ],
    );

String _page(String titre, List<String> flexions, {bool lemme = false}) =>
    jsonEncode({'titre': titre, 'flexions': flexions, 'lemme': lemme});

void main() {
  group('La définition d\'une forme', () {
    test('un verbe conjugué', () {
      final forme = analyserFlexions([
        "# ''Troisième personne du singulier de l’imparfait de l’indicatif de'' [[gicler]].",
      ])!;
      expect(forme.definition,
          "Forme de « gicler » : troisième personne du singulier de l'imparfait de l'indicatif.");
      expect(forme.origine, 'Son origine est celle de « gicler ».');
    });

    test('un participe passé, avec « du verbe »', () {
      expect(
        analyserFlexions(["# ''Participe passé féminin singulier du verbe'' [[doser]]."])!
            .definition,
        'Forme de « doser » : participe passé féminin singulier.',
      );
    });

    test('un pluriel avec un lien sur une langue et un modèle', () {
      expect(
        analyserFlexions(["# ''Pluriel de'' [[soutenable#fr|soutenable]] {{pron|x|fr}}."])!
            .definition,
        'Forme de « soutenable » : pluriel.',
      );
    });

    test('le lemme est le lien après « de », pas un lien de précision', () {
      expect(
        analyserFlexions([
          "# ''Masculin singulier de'' [[nouveau]] ''employé devant une voyelle ou un'' [[h muet]].",
        ])!
            .definition,
        'Forme de « nouveau » : masculin singulier.',
      );
      expect(
        analyserFlexions([
          "# ''Première personne du singulier du'' [[passé simple]] ''du verbe'' [[transférer]].",
        ])!
            .definition,
        'Forme de « transférer » : première personne du singulier du passé simple.',
      );
    });

    test('un lemme écrit avec le modèle « lien »', () {
      expect(
        analyserFlexions(["# ''Pluriel de ''{{lien|sérialité|fr}}."])!.definition,
        'Forme de « sérialité » : pluriel.',
      );
      expect(
        analyserFlexions(["# ''Pluriel d''’{{lien|aquilon|fr}}''.''"])!.definition,
        "Forme de « aquilon » : pluriel.",
      );
    });

    test('plusieurs sens du même lemme sont réunis', () {
      expect(
        analyserFlexions([
          "# ''Première personne du singulier du présent de l’indicatif de'' [[aimer]].",
          "# ''Première personne du singulier du présent du subjonctif de'' [[aimer]].",
        ])!
            .definition,
        "Forme de « aimer » : première personne du singulier du présent de l'indicatif"
        " ; première personne du singulier du présent du subjonctif.",
      );
    });

    test('plusieurs lemmes sont nommés tous les deux', () {
      final forme = analyserFlexions([
        "# ''Pluriel de'' [[ours]].",
        "# ''Féminin de'' [[ourse]].",
      ])!;
      expect(forme.definition,
          'Forme de « ours » : pluriel ; forme de « ourse » : féminin.');
      expect(forme.origine, 'Son origine est celle de « ours » et de « ourse ».');
    });

    test('sans lemme, rien n\'est inventé', () {
      expect(analyserFlexions(["# ''Forme étrange.''"]), isNull);
    });
  });

  group('Les lemmes', () {
    String lemme(String titre, List<String> definitions, String etymologie) =>
        jsonEncode({
          'titre': titre,
          'flexions': <String>[],
          'lemme': true,
          'definitions': definitions,
          'etymologie': etymologie,
        });

    test('définitions numérotées et étymologie', () {
      final r = lemmesDepuisExtrait([
        lemme('cave', ['Lieu souterrain.', 'Vin en bouteille.'], 'Du latin cavus.'),
      ], _donnees());

      expect(r.lignes, [
        'CAVE|cave|C5|1. Lieu souterrain. 2. Vin en bouteille.|Du latin cavus.|',
      ]);
      expect(r.avecEtymologie, 1);
    });

    test('une seule définition n\'est pas numérotée, sans étymologie', () {
      final r = lemmesDepuisExtrait([lemme('cave', ['Lieu souterrain.'], '')], _donnees());
      expect(r.lignes, ['CAVE|cave|C5|Lieu souterrain.||']);
      expect(r.avecEtymologie, 0);
    });

    test('une date seule n\'est pas une étymologie', () {
      expect(nettoyerEtymologie('XVe siècle.'), '');
      expect(nettoyerEtymologie('1254'), '');
      expect(nettoyerEtymologie('?e siècle Du latin instituo.'), 'Du latin instituo.');
      expect(nettoyerEtymologie('1254 Du latin commissarius.'), 'Du latin commissarius.');
    });

    test('la ligne produite se réimporte sans erreur', () {
      final donnees = _donnees();
      final r = lemmesDepuisExtrait([
        lemme('cave', ['Lieu | souterrain.'], 'Du latin cavus.'),
      ], donnees);
      final import = importer([enteteAvecOrigine, ...r.lignes], donnees);
      expect(import.erreurs, isEmpty);
    });

    test('sans définition, déjà fait ou absent : laissé', () {
      final r = lemmesDepuisExtrait([
        lemme('cave', [], 'Du latin.'),
        lemme('giclait', ['x y z.'], ''),
      ], _donnees(), dejaFaits: {'GICLAIT'});
      expect(r.lignes, isEmpty);
      expect(r.sansDefinition, 1);
      expect(r.absents, 1, reason: 'ARMILLES n\'a pas de page');
    });
  });

  group('Le fichier des formes', () {
    test('une forme est reconnue avec son lemme', () {
      final resultat = formesDepuisExtrait([
        _page('giclait', ["# ''Troisième personne du singulier de l’imparfait de l’indicatif de'' [[gicler]]."]),
      ], _donnees());

      expect(resultat.formes.keys, ['GICLAIT']);
      expect(resultat.formes['GICLAIT']!.definition,
          "Forme de « gicler » : troisième personne du singulier de l'imparfait de l'indicatif.");
    });

    test('compte ce qu\'il ne traite pas : mixtes, illisibles, absents', () {
      final resultat = formesDepuisExtrait([
        _page('giclait', ["# ''Pluriel de'' [[gicler]]."], lemme: true),
        _page('armilles', ["# ''Forme étrange.''"]),
      ], _donnees());

      expect(resultat.formes, isEmpty);
      expect(resultat.mixtes, 1);
      expect(resultat.illisibles, 1);
      expect(resultat.absents, 1, reason: 'CAVE n\'a pas de page dans l\'extrait');
    });

    test('un lemme seul et un mot complet sont laissés', () {
      final resultat = formesDepuisExtrait([
        _page('cave', [], lemme: true),
        _page('avec', ["# ''Pluriel de'' [[ave]]."]),
      ], _donnees());

      expect(resultat.formes, isEmpty);
    });

    test('filtre par catégorie', () {
      final resultat = formesDepuisExtrait([
        _page('giclait', ["# ''Pluriel de'' [[gicler]]."]),
      ], _donnees(), categories: {'C1'});
      expect(resultat.formes, isEmpty);
    });

    test('le JSON range les descriptions une seule fois', () {
      final resultat = formesDepuisExtrait([
        _page('giclait', ["# ''Pluriel de'' [[gicler]]."]),
        _page('armilles', ["# ''Pluriel de'' [[armille]]."]),
      ], _donnees());
      final json = formesEnJson(resultat.formes);

      expect(json['descriptions'], ['pluriel']);
      expect(json['formes'], {
        'GICLAIT': [['gicler', 0]],
        'ARMILLES': [['armille', 0]],
      });
    });

    test('le jeu relit le fichier et en refait la phrase', () {
      final resultat = formesDepuisExtrait([
        _page('giclait', ["# ''Pluriel de'' [[gicler]]."]),
      ], _donnees());
      final donnees = DonneesDeTest(
        genere: 'test',
        mots: const {},
        orthographes: const {},
        partie: [EntreePartie.depuisFormes(5, ['giclait'])],
        formes: DonneesJeu.fromJson(
          const {'genere': '', 'mots': <String, dynamic>{}, 'orthographes': <String, dynamic>{}},
          const {'degres': <String, dynamic>{}},
          const {},
          jsonDecode(jsonEncode(formesEnJson(resultat.formes))) as Map<String, dynamic>,
        ).formes,
      );

      final mot = donnees.sensDe('GICLAIT').single.mot;
      expect(mot.definition, 'Forme de « gicler » : pluriel.');
      expect(mot.fiche.enUnePhrase, 'Son origine est celle de « gicler ».');
      expect(mot.definitionARelire, isTrue);
    });

    test('un texte importé à la main passe avant la forme', () {
      final donnees = DonneesDeTest(
        genere: 'test',
        mots: const {},
        orthographes: const {},
        partie: [EntreePartie.depuisFormes(5, ['giclait'])],
        complements: {'GICLAIT': const Complement(definition: 'À la main.')},
        formes: const {
          'GICLAIT': Forme([(lemme: 'gicler', descriptions: ['pluriel'])]),
        },
      );
      expect(donnees.sensDe('GICLAIT').single.mot.definition, 'À la main.');
    });
  });
}
