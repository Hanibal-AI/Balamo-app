import 'package:balamo/models/donnees_jeu.dart';
import 'package:balamo/models/mot.dart';
import 'package:balamo/services/depot_donnees.dart';
import 'package:balamo/widgets/mini_markdown.dart';
import 'package:flutter_test/flutter_test.dart';

import '../tool/importer_fiches.dart';
import 'aides.dart';

/// Un mot inconnu du dictionnaire (CAVE) et son anagramme déjà définie (AVEC).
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
        EntreePartie.depuisFormes(1, ['cave', 'avec']),
      ],
    );

Map<String, dynamic> _cave({
  String id = 'CAVE',
  String mot = 'cave',
  String categorie = 'C1',
  List<String>? etymologie,
}) =>
    {
      'id': id,
      'mot': mot,
      'categorie': categorie,
      'definition': 'Pièce en sous-sol.',
      'etymologie': etymologie ??
          [
            'En une phrase : cave vient du latin « cava », le creux.',
            "C'est l'histoire d'un trou devenu une pièce.",
            'Étape 1 — Le creux (latin)',
            'Le latin *cavus « creux ».',
            '- Ier siècle : cava.',
            '- XIIe siècle : cave.',
            'Puis le mot entre en français.',
            '🎮 Analogie : un trou dans une carte.',
            'Étape 2 : Le français',
            'Le mot est stable.',
            '🧭 À retenir',
            '- Chaîne : cavus → cava → cave.',
            '- Fil rouge : le creux.',
            'Sources :',
            '- CNRTL, « cave » : https://www.cnrtl.fr/etymologie/cave',
            '- Wikipédia, Cave (page) : https://fr.wikipedia.org/wiki/Cave_(page)',
          ],
    };

void main() {
  group("L'import des fiches", () {
    test('range les paragraphes en phrase, étapes, à retenir et sources', () {
      final resultat = importerFiches({
        'mots': [_cave()],
      }, _donnees());

      expect(resultat.erreurs, isEmpty);
      final cave = resultat.fiches['CAVE']!;
      expect(cave['definition'], 'Pièce en sous-sol.');
      final fiche = cave['fiche']! as Map<String, dynamic>;
      expect(fiche['en_une_phrase'],
          'cave vient du latin « cava », le creux.');
      expect(fiche['origine'], "C'est l'histoire d'un trou devenu une pièce.");
      expect(fiche['a_retenir'],
          '- Chaîne : cavus → cava → cave.\n- Fil rouge : le creux.');

      final etapes = fiche['etapes']! as List;
      expect(etapes, hasLength(2));
      expect((etapes[0] as Map)['titre'], 'Étape 1 — Le creux (latin)');
      expect((etapes[1] as Map)['titre'], 'Étape 2 — Le français',
          reason: 'le séparateur « : » est ramené à « — »');
    });

    test('les étoiles, les puces et les analogies sont mises en forme', () {
      final resultat = importerFiches({
        'mots': [_cave()],
      }, _donnees());
      final fiche = resultat.fiches['CAVE']!['fiche']! as Map<String, dynamic>;
      final texte = ((fiche['etapes']! as List).first as Map)['texte'] as String;

      expect(texte, startsWith(r'Le latin \*cavus « creux ».'),
          reason: 'une étoile de forme reconstituée ne devient pas italique');
      expect(texte, contains('\n\n- Ier siècle : cava.\n- XIIe siècle : cave.\n\n'),
          reason: 'liste séparée du texte, une puce par ligne');
      expect(texte, endsWith('🎮 **Analogie :** un trou dans une carte.'));
    });

    test('une source devient un lien, parenthèses d\'adresse comprises', () {
      final resultat = importerFiches({
        'mots': [_cave()],
      }, _donnees());
      final fiche = resultat.fiches['CAVE']!['fiche']! as Map<String, dynamic>;

      expect(fiche['sources'],
          '- [CNRTL, « cave »](https://www.cnrtl.fr/etymologie/cave)\n'
          '- [Wikipédia, Cave (page)](https://fr.wikipedia.org/wiki/Cave_(page%29)');
    });

    test('une forme sans étape est acceptée', () {
      final resultat = importerFiches({
        'mots': [
          _cave(etymologie: [
            'Étymologie de cave, dont « caves » est une forme.',
            'En une phrase : le creux.',
            '🧭 À retenir',
            '- Chaîne : cava → cave.',
            'Sources :',
            '- CNRTL, « cave » : https://www.cnrtl.fr/etymologie/cave',
          ]),
        ],
      }, _donnees());

      expect(resultat.erreurs, isEmpty);
      final fiche = resultat.fiches['CAVE']!['fiche']! as Map<String, dynamic>;
      expect(fiche['etapes'], isEmpty);
      expect(fiche['origine'], 'Étymologie de cave, dont « caves » est une forme.');
    });

    test('refuse les entrées fautives, garde les bonnes', () {
      final resultat = importerFiches({
        'mots': [
          _cave(id: 'XYZ'),
          _cave(mot: 'cage'),
          _cave(id: 'AVEC', mot: 'avec', etymologie: ['Rien de structuré.']),
          _cave(),
          _cave(),
        ],
      }, _donnees());

      expect(resultat.erreurs, hasLength(4));
      expect(resultat.erreurs[0], contains('id inconnu'));
      expect(resultat.erreurs[1], contains('doit avoir le mot « cave »'));
      expect(resultat.erreurs[2], contains('« En une phrase » manquant'));
      expect(resultat.erreurs[3], contains('en double'));
      expect(resultat.erreurs[2], startsWith('Entrée 3 (AVEC)'));
      expect(resultat.fiches.keys, ['CAVE']);
    });

    test('ne remplace pas ce que le dictionnaire dit déjà', () {
      final resultat = importerFiches({
        'mots': [_cave(id: 'AVEC', mot: 'avec')],
      }, _donnees());

      expect(resultat.fiches, isEmpty);
      expect(resultat.dejaCouverts, 1);
    });

    test('porte l\'indice d\'origine et refuse celui qui nomme le mot', () {
      final bon = _cave()..['indice_origine'] = 'vient d\'un creux';
      final mauvais = _cave(id: 'AVEC', mot: 'avec')
        ..['indice_origine'] = 'avec vient du latin';
      final resultat = importerFiches({
        'mots': [bon, mauvais],
      }, _donnees());

      expect(resultat.fiches['CAVE']!['indice_origine'], 'vient d\'un creux');
      expect(resultat.erreurs.single, contains('contient le mot « avec »'));
    });

    test('refuse un fichier sans liste « mots »', () {
      expect(() => importerFiches({'autre': 1}, _donnees()),
          throwsFormatException);
    });
  });

  group('Les fiches dans le jeu', () {
    test('une fiche complète remplace la phrase du CSV, la définition est gardée', () {
      final fusion = DepotDonnees.fusionner({
        'CAVE': {'definition': 'Du CSV.', 'etymologie': 'Phrase du CSV.'},
        'AVEC': {'definition': 'Autre.'},
      }, {
        'CAVE': {
          'fiche': {'en_une_phrase': 'Fiche.', 'etapes': []},
        },
      });

      expect(fusion['AVEC'], {'definition': 'Autre.'});
      final cave = Complement.fromJson(fusion['CAVE'] as Map<String, dynamic>);
      expect(cave.definition, 'Du CSV.');
      expect(cave.fiche!.enUnePhrase, 'Fiche.');
    });

    test('un mot absent du dictionnaire affiche sa fiche et sa définition à relire', () {
      final donnees = DonneesDeTest(
        genere: 'test',
        mots: const {},
        orthographes: const {},
        partie: [EntreePartie.depuisFormes(1, ['cave', 'avec'])],
        complements: {
          'CAVE': Complement.fromJson({
            'definition': 'Sous-sol.',
            'fiche': {
              'en_une_phrase': 'Du latin.',
              'etapes': [
                {'titre': 'Étape 1 — Le creux', 'texte': 'Cavus.'},
              ],
            },
          }),
        },
      );
      final mot = donnees.sensDe('CAVE').single.mot;

      expect(mot.definitionARelire, isTrue);
      expect(mot.aEtymologie, isTrue);
      expect(mot.fiche.etapes.single.titre, 'Étape 1 — Le creux');
    });

    test('les données embarquées donnent une fiche aux 613 mots importés', () {
      final donnees = chargerVraiesDonnees();
      final avec = donnees.sensDe('AVEC').single.mot;

      expect(avec.definition, isNotEmpty);
      expect(avec.fiche.enUnePhrase, isNotEmpty);
      expect(avec.fiche.etapes, hasLength(4));
      expect(avec.fiche.sources, contains('](https://'));
      expect(donnees.complements.length, greaterThanOrEqualTo(613));
    });

    test('tous les textes importés se lisent sans étoile ni balise perdue', () {
      for (final MapEntry(:key, :value) in chargerVraiesDonnees().complements.entries) {
        final fiche = value.fiche;
        if (fiche == null) continue;
        final textes = [
          fiche.enUnePhrase,
          fiche.origine,
          fiche.aRetenir,
          fiche.sources,
          for (final e in fiche.etapes) ...[e.titre, e.texte],
        ];
        for (final texte in textes) {
          final lu = analyserMarkdown(texte)
              .expand((b) => switch (b) {
                    ParagrapheMd(:final segments) => segments,
                    ListeMd(:final elements) => elements.expand((e) => e),
                  })
              .map((s) => s.texte)
              .join();
          expect(lu, isNot(contains('**')), reason: key);
          expect(lu, isNot(contains(']('), ), reason: key);
        }
      }
    });
  });
}
