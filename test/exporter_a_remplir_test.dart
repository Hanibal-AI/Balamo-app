import 'package:balamo/models/donnees_jeu.dart';
import 'package:balamo/models/mot.dart';
import 'package:flutter_test/flutter_test.dart';

import '../tool/exporter_a_remplir.dart';
import '../tool/importer_definitions.dart';
import 'aides.dart';

const _entete = 'id|mot|categorie|definition|etymologie|indice_origine';

/// CAVE sans rien, AVEC avec définition seule, RIDE complet, et une série C2.
DonneesJeu _donnees() => DonneesDeTest(
      genere: 'test',
      mots: {
        'Avec': Mot.vide('avec')
            .completePar(const Complement(definition: 'En compagnie de.')),
        'Ride': Mot.vide('ride').completePar(const Complement(
            definition: 'Pli de la peau.', etymologie: 'Du germanique.')),
      },
      orthographes: {
        'AVEC': [const Lecture(forme: 'avec', note: 'Avec')],
        'RIDE': [const Lecture(forme: 'ride', note: 'Ride')],
      },
      partie: [
        EntreePartie.depuisFormes(1, ['cave', 'avec']),
        EntreePartie.depuisFormes(1, ['ride']),
        EntreePartie.depuisFormes(2, ['jade']),
      ],
    );

void main() {
  group("L'export à remplir", () {
    test('liste ce qui manque, dans l\'ordre de la Mastergrid', () {
      expect(exporterARemplir(_donnees()), [
        _entete,
        'CAVE|cave|C1|||',
        'AVEC|avec|C1|En compagnie de.||',
        'JADE|jade|C2|||',
      ]);
    });

    test('un mot qui a déjà son étymologie n\'est pas exporté', () {
      final ids = exporterARemplir(_donnees()).map((l) => l.split('|').first);
      expect(ids, isNot(contains('RIDE')));
    });

    test('filtre par catégorie et découpe en lots', () {
      expect(exporterARemplir(_donnees(), categories: {'C2'}),
          [_entete, 'JADE|jade|C2|||']);
      expect(exporterARemplir(_donnees(), saut: 1, limite: 1),
          [_entete, 'AVEC|avec|C1|En compagnie de.||']);
    });

    test('un texte nettoyé : ni barre verticale ni retour à la ligne', () {
      final donnees = DonneesDeTest(
        genere: 'test',
        mots: {
          'Avec': Mot.vide('avec').completePar(
              const Complement(definition: 'Un | deux\nligne.')),
        },
        orthographes: {
          'AVEC': [const Lecture(forme: 'avec', note: 'Avec')],
        },
        partie: [EntreePartie.depuisFormes(1, ['avec'])],
      );
      expect(exporterARemplir(donnees).last, 'AVEC|avec|C1|Un / deux ligne.||');
    });

    test('le fichier exporté se réimporte sans erreur', () {
      final donnees = _donnees();
      final resultat = importer(exporterARemplir(donnees), donnees);
      expect(resultat.erreurs, isEmpty);
    });

    test('sur les vraies données : seuls les mots sans étymologie sont exportés', () {
      final donnees = chargerVraiesDonnees();
      final ids = exporterARemplir(donnees).skip(1).map((l) => l.split('|').first);

      expect(ids, isNotEmpty);
      expect(ids, isNot(contains('AVEC')), reason: 'AVEC a une fiche complète');
      for (final id in ids.take(500)) {
        expect(donnees.sensDe(id).any((s) => s.mot.aEtymologie), isFalse, reason: id);
      }
    });
  });
}
