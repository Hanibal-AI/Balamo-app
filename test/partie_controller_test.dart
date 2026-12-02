import 'dart:math';

import 'package:balamo/logic/partie_controller.dart';
import 'package:balamo/logic/regles.dart';
import 'package:balamo/models/etat_manche.dart';
import 'package:balamo/models/niveau.dart';
import 'package:balamo/services/stockage.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import 'aides.dart';

void main() {
  group('Le pari', () {
    test('bon « oui » en facile : +10, la recherche commence', () {
      final partie = creerPartie(donneesDeTest())..commencerPartie();
      expect(partie.vue, Vue.jeu);
      expect(partie.phase, Phase.pari);
      expect(partie.pariValidable, isFalse);

      partie.choisirPari(true);
      expect(partie.demandeCombien, isFalse, reason: 'pas de « combien » en facile');
      expect(partie.pariValidable, isTrue);
      partie.validerPari();

      expect(partie.score, 10);
      expect(partie.verdict!.juste, isTrue);
      expect(partie.phase, Phase.recherche);
      expect(partie.chevalet.map((j) => j.lettre).toList()..sort(),
          'TROUPE'.split('')..sort());
      expect(partie.chevalet.map((j) => j.lettre).join(), isNot('TROUPE'),
          reason: 'les jetons ne sont pas distribués dans l\'ordre du mot');
      expect(partie.plateau, isEmpty);
    });

    test('mauvais pari : aucun point, mais on cherche quand même', () {
      final partie = creerPartie(donneesDeTest())..commencerPartie();
      partie
        ..choisirPari(false)
        ..validerPari();
      expect(partie.score, 0);
      expect(partie.verdict!.juste, isFalse);
      expect(partie.verdict!.texte, contains('2 anagrammes'));
      expect(partie.phase, Phase.recherche);
    });

    test('bon « non » sur un piège : +30 et révélation immédiate', () {
      final partie = creerPartie(donneesDeTest(anagrammes: const []))..commencerPartie();
      partie
        ..choisirPari(false)
        ..validerPari();
      expect(partie.score, 30);
      expect(partie.phase, Phase.terminee);
      expect(partie.orthographeRevelee, 'TROUPE');
      expect(partie.revelationPiege, isTrue);
      expect(partie.journal.single.pariJuste, isTrue);
    });

    test('intermédiaire : il faut dire combien ; le bon nombre rapporte +30, le tout ×2', () {
      final partie = creerPartie(
        donneesDeTest(),
        niveau: Niveau.n4,
      )..commencerPartie();
      partie.choisirPari(true);
      expect(partie.demandeCombien, isTrue);
      expect(partie.pariValidable, isFalse);
      partie
        ..choisirNombre(2)
        ..validerPari();
      expect(partie.score, 30 * 2, reason: 'le bon nombre remplace le +10, il ne s\'y ajoute pas');
    });

    test('un mauvais nombre ne rapporte que le pari', () {
      final partie = creerPartie(
        donneesDeTest(),
        niveau: Niveau.n4,
      )..commencerPartie();
      partie
        ..choisirPari(true)
        ..choisirNombre(3)
        ..validerPari();
      expect(partie.score, 10 * 2);
    });

    test('« 3+ » vaut pour trois anagrammes ou plus', () {
      expect(Regles.nombreJuste(3, 3), isTrue);
      expect(Regles.nombreJuste(3, 5), isTrue);
      expect(Regles.nombreJuste(2, 3), isFalse);
      expect(Regles.nombreJuste(null, 1), isFalse);
    });

    test('bon « non » sur un piège : +50 aux niveaux 4 à 7, ×2 au niveau 4', () {
      final partie = creerPartie(donneesDeTest(anagrammes: const []),
          niveau: Niveau.n4)
        ..commencerPartie()
        ..choisirPari(false)
        ..validerPari();
      expect(partie.score, 50 * 2);
    });

    test('un « non » sur un mot à anagrammes ne rapporte rien', () {
      final partie = creerPartie(donneesDeTest(), niveau: Niveau.n4)
        ..commencerPartie()
        ..choisirPari(false)
        ..validerPari();
      expect(partie.score, 0);
    });

    test('Coup sûr : un pari juste vaut double, le jeton ne sert qu\'une fois', () {
      final partie = creerPartie(donneesDeTest(anagrammes: const []),
          niveau: Niveau.n10)
        ..commencerPartie();
      expect(partie.coupSurDisponible, isTrue);
      partie
        ..basculerCoupSur()
        ..choisirPari(false)
        ..validerPari();
      expect(partie.scoreSansVitesse, 30 * 2 * 5, reason: 'bon « non » doublé, ×5');
      expect(partie.coupSurDisponible, isFalse);
    });

    test('Coup sûr sur un pari faux : le jeton est perdu, aucun point ne l\'est', () {
      final partie = creerPartie(donneesDeTest(), niveau: Niveau.n7)
        ..commencerPartie()
        ..basculerCoupSur()
        ..choisirPari(false)
        ..validerPari();
      expect(partie.score, 0);
      expect(partie.coupSurDisponible, isFalse);
      expect(partie.verdict!.texte, contains('Coup sûr'));
    });

    test('pas de Coup sûr avant le niveau 7', () {
      final partie = creerPartie(donneesDeTest(), niveau: Niveau.n6)
        ..commencerPartie();
      expect(partie.coupSurDisponible, isFalse);
    });

    test('délai du pari : passé 10 s au niveau 3, le pari est non joué', () {
      fakeAsync((async) {
        final horloge = HorlogeDeTest();
        final partie = creerPartie(donneesDeTest(),
            niveau: Niveau.n3, horloge: horloge)
          ..commencerPartie();
        expect(partie.secondesPariRestantes, 10);
        partie.choisirPari(true); // choisi, mais jamais validé

        horloge.avancer(const Duration(seconds: 11));
        async.elapse(const Duration(seconds: 11));

        expect(partie.phase, Phase.recherche, reason: 'la recherche commence');
        expect(partie.score, 0);
        expect(partie.verdict!.juste, isFalse);
        expect(partie.verdict!.texte, contains('non joué'));
        expect(partie.secondesPariRestantes, isNull);
        partie.dispose();
      });
    });

    test('pas de délai de pari aux niveaux 1 et 2', () {
      for (final niveau in [Niveau.n1, Niveau.n2]) {
        final partie = creerPartie(donneesDeTest(), niveau: niveau)
          ..commencerPartie();
        expect(partie.secondesPariRestantes, isNull);
        partie.dispose();
      }
    });
  });

  group('La recherche', () {
    test('une anagramme trouvée : +15, le mot est révélé, les jetons reviennent', () {
      fakeAsync((async) {
        final partie = creerPartie(donneesDeTest())..commencerPartie();
        partie
          ..choisirPari(true)
          ..validerPari();
        poser(partie, 'POUTRE');

        expect(partie.score, 10 + 15);
        expect(partie.trouvees, ['POUTRE']);
        expect(partie.etatPlateau, EtatPlateau.gagne);
        expect(partie.ton, TonMessage.ok);
        expect(partie.orthographeRevelee, 'POUTRE');
        expect(partie.phase, Phase.recherche, reason: 'il en reste une à trouver');

        async.elapse(Regles.delaiRetourJetons);
        expect(partie.plateau, isEmpty);
        expect(partie.chevalet, hasLength(6));
        expect(partie.etatPlateau, EtatPlateau.neutre);
      });
    });

    test('toutes trouvées : bonus +10 et fin de la manche', () {
      final partie = creerPartie(donneesDeTest())..commencerPartie();
      partie
        ..choisirPari(true)
        ..validerPari();
      poser(partie, 'POUTRE');
      poser(partie, 'TOUPER');

      expect(partie.score, 10 + 15 + 15 + 10);
      expect(partie.phase, Phase.terminee);
      expect(partie.message, contains('Toutes trouvées'));
      expect(partie.journal.single.trouvees, 2);
      expect(partie.journal.single.points, 50);
    });

    test('le mot de départ, une redite et un mot inconnu ne rapportent rien', () {
      final partie = creerPartie(donneesDeTest())..commencerPartie();
      partie
        ..choisirPari(true)
        ..validerPari();

      poser(partie, 'TROUPE');
      expect(partie.message, contains('mot de départ'));
      expect(partie.score, 10);

      poser(partie, 'EPORTU');
      expect(partie.etatPlateau, EtatPlateau.refuse);
      expect(partie.ton, TonMessage.non);
      expect(partie.refus, 1);
      expect(partie.score, 10);

      poser(partie, 'POUTRE');
      poser(partie, 'POUTRE');
      expect(partie.message, contains('déjà trouvée'));
      expect(partie.score, 25);
    });

    test('un plateau incomplet efface le message', () {
      final partie = creerPartie(donneesDeTest())..commencerPartie();
      partie
        ..choisirPari(true)
        ..validerPari();
      poser(partie, 'EPORTU');
      expect(partie.message, isNotEmpty);
      partie.basculerJeton(partie.plateau.last.id);
      expect(partie.message, isEmpty);
      expect(partie.etatPlateau, EtatPlateau.neutre);
    });

    test('glisser un jeton le place où l\'on veut, sans valider avant de le lâcher', () {
      final partie = creerPartie(donneesDeTest(tuiles: 'CHIEN', anagrammes: const ['NICHE', 'CHINE']))
        ..commencerPartie();
      partie
        ..choisirPari(true)
        ..validerPari();
      Jeton jeton(String l) => [...partie.plateau, ...partie.chevalet].firstWhere((j) => j.lettre == l);

      // On compose N-I-C-H-E en glissant chaque jeton en tête du plateau, à l'envers.
      for (final lettre in 'EHCIN'.split('')) {
        partie.deplacerJeton(jeton(lettre).id, Zone.plateau, 0);
      }
      expect(partie.motPose, 'NICHE');
      expect(partie.trouvees, isEmpty, reason: 'rien n\'est validé pendant le glisser');

      partie.relacherJeton(jeton('N').id);
      expect(partie.trouvees, ['NICHE']);

      // Réordonner au sein du plateau : N passe à la fin.
      partie.deplacerJeton(jeton('N').id, Zone.plateau, 4);
      expect(partie.motPose, 'ICHEN');
      // Et retour au chevalet, en première place.
      partie.deplacerJeton(jeton('N').id, Zone.chevalet, 0);
      expect(partie.motPose, 'ICHE');
      expect(partie.chevalet.first.lettre, 'N');
    });

    test('« voir les réponses » termine la manche et révèle une anagramme manquée', () {
      final partie = creerPartie(donneesDeTest())..commencerPartie();
      partie
        ..choisirPari(true)
        ..validerPari();
      poser(partie, 'POUTRE');
      partie.abandonner();

      expect(partie.phase, Phase.terminee);
      expect(partie.orthographeRevelee, 'TOUPER');
      expect(partie.score, 25, reason: 'pas de bonus, rien pour le mot manqué');
      expect(partie.masque('TOUPER'), 'TOUPER', reason: 'tout est dévoilé');
    });
  });

  group('Les indices', () {
    test('un indice dévoile une lettre et coûte 5 points', () {
      final partie = creerPartie(donneesDeTest())..commencerPartie();
      partie
        ..choisirPari(true)
        ..validerPari();
      expect(partie.indicePropose, isTrue);
      expect(partie.masque('POUTRE'), '······');

      partie.demanderIndice();
      expect(partie.masque('POUTRE'), 'P·····');
      expect(partie.masque('TOUPER'), 'T·····');
      expect(partie.score, 10 - Niveau.n1.prixIndice(0));
      expect(partie.journal.single.indices, 1);
      expect(partie.journal.single.points, 5);
      expect(partie.message, contains('−5'));
    });

    test('un indice ne fait jamais descendre un mot sous zéro, ni les mots passés', () {
      final partie = creerPartie(donneesDeTest())..commencerPartie();
      partie
        ..choisirPari(false) // mauvais pari : 0 point
        ..validerPari()
        ..demanderIndice();
      expect(partie.indices, 1);
      expect(partie.score, 0);
      expect(partie.journal.single.points, 0);
      expect(partie.masque('POUTRE'), 'P·····');
    });

    test('un indice se paie sur le mot en cours, pas sur les mots déjà joués', () {
      final partie = creerPartie(donneesDeTest())..commencerPartie();
      partie
        ..choisirPari(true)
        ..validerPari();
      poser(partie, 'POUTRE');
      poser(partie, 'TOUPER'); // mot fini : 50 points
      partie.suivant();
      expect(partie.score, 50);
    });

    test('le prix monte à chaque indice d\'un même mot (niveau 4 : 10, 15, 20)', () {
      final partie = creerPartie(donneesDeTest(), niveau: Niveau.n4)
        ..commencerPartie()
        ..choisirPari(true)
        ..choisirNombre(2)
        ..validerPari();
      expect(partie.coutIndice, 10);
      partie.demanderIndice();
      expect(partie.coutIndice, 15);
      partie.demanderIndice();
      expect(partie.coutIndice, 20);
      expect(partie.score, (30 * 2) - 25, reason: 'pari 60, indices 10 + 15');
    });

    test('exemple de la fiche : MERCI au niveau 4, un indice → 60 points', () {
      final partie = creerPartie(
          donneesDeTest(tuiles: 'MERCI', anagrammes: const ['CRIME']),
          niveau: Niveau.n4)
        ..commencerPartie()
        ..choisirPari(true)
        ..choisirNombre(2) // mauvais nombre : +10
        ..validerPari()
        ..demanderIndice(); // −10
      poser(partie, 'CRIME');
      expect(partie.score, (10 + 15 + 10) * 2 - 10);
    });

    test('la dernière lettre n\'est jamais offerte', () {
      final partie = creerPartie(donneesDeTest(tuiles: 'SEL', anagrammes: const ['LES']))
        ..commencerPartie();
      partie
        ..choisirPari(true)
        ..validerPari();
      partie
        ..demanderIndice()
        ..demanderIndice();
      expect(partie.masque('LES'), 'LE·');
      expect(partie.indicesEpuises, isTrue);
      expect(partie.score, 0);

      partie.demanderIndice();
      expect(partie.indices, 2);
    });

    test('le score baisse, mais le record garde le meilleur score atteint', () {
      final stockage = StockageMemoire();
      final partie = creerPartie(donneesDeTest(), stockage: stockage)..commencerPartie();
      partie
        ..choisirPari(true)
        ..validerPari();
      poser(partie, 'POUTRE'); // 25 points
      partie.demanderIndice(); // 20 points
      expect(partie.score, 20);
      expect(partie.record, 25);
      expect(stockage.lireRecord(Niveau.n1), 25);
    });

    test('le prix et le nombre d\'indices suivent le niveau', () {
      for (final niveau in [Niveau.n4, Niveau.n5, Niveau.n10]) {
        final partie = creerPartie(
          donneesDeTest(anagrammes: const ['POUTRE']),
          niveau: niveau,
        )..commencerPartie();
        partie
          ..choisirPari(true)
          ..choisirNombre(1)
          ..validerPari();
        expect(partie.coutIndice, niveau.prixIndices.first);
        final score = partie.score;

        for (var i = 0; i < 5; i++) {
          partie.demanderIndice();
        }
        final achetes = niveau.indicesMax!;
        final cout = [for (var i = 0; i < achetes; i++) niveau.prixIndice(i)]
            .reduce((a, b) => a + b);
        expect(partie.indices, achetes, reason: '${niveau.numero}');
        expect(partie.score, max(0, score - cout));
        partie.dispose();
      }
    });
  });

  group('Le chrono (compétition)', () {
    test('90 secondes, puis la manche s\'arrête toute seule', () {
      fakeAsync((async) {
        final horloge = HorlogeDeTest();
        final partie = creerPartie(
          donneesDeTest(),
          niveau: Niveau.n3,
          horloge: horloge,
        )..commencerPartie();
        expect(partie.secondesRestantes, isNull, reason: 'pas de chrono pendant le pari');
        partie
          ..choisirPari(true)
          ..validerPari();
        expect(partie.secondesRestantes, 90);
        expect(partie.chronoUrgent, isFalse);

        void attendre(Duration d) {
          horloge.avancer(d);
          async.elapse(d);
        }

        attendre(const Duration(seconds: 80));
        expect(partie.secondesRestantes, 10);
        expect(partie.chronoUrgent, isTrue);
        expect(partie.phase, Phase.recherche);

        attendre(const Duration(seconds: 11));
        expect(partie.phase, Phase.terminee);
        expect(partie.message, startsWith('Temps écoulé.'));
        expect(partie.secondesRestantes, isNull);
      });
    });

    test('trouver le mot ×4 au niveau 9, avec le bonus Éclair de +30 %', () {
      final partie = creerPartie(
        donneesDeTest(anagrammes: const ['POUTRE']),
        niveau: Niveau.n9,
      )..commencerPartie();
      partie
        ..choisirPari(true)
        ..choisirNombre(1)
        ..validerPari();
      poser(partie, 'POUTRE');
      expect(partie.scoreSansVitesse, (30 + 15 + 10) * 4);
      expect(partie.score, ((30 + 15 + 10) * 4 * 1.3).round());
      expect(partie.secondesRestantes, isNull, reason: 'le chrono s\'arrête avec la manche');
    });

    test('lire un mot trouvé met le chrono en pause jusqu\'au geste suivant', () {
      fakeAsync((async) {
        final horloge = HorlogeDeTest();
        final partie = creerPartie(donneesDeTest(),
            niveau: Niveau.n3, horloge: horloge)
          ..commencerPartie()
          ..choisirPari(true)
          ..validerPari();
        void attendre(int secondes) {
          horloge.avancer(Duration(seconds: secondes));
          async.elapse(Duration(seconds: secondes));
        }

        attendre(10);
        poser(partie, 'POUTRE'); // il en reste une : le mot est à lire
        expect(partie.chronoEnPause, isTrue);
        expect(partie.secondesRestantes, 80);

        attendre(300); // la lecture dure aussi longtemps qu'il faut
        expect(partie.phase, Phase.recherche, reason: 'pas de temps écoulé en pause');
        expect(partie.secondesRestantes, 80);

        partie.basculerJeton(partie.chevalet.first.id);
        expect(partie.chronoEnPause, isFalse);
        attendre(5);
        expect(partie.secondesRestantes, 75);
        partie.dispose();
      });
    });

    test('toucher la pastille ou lire une origine : pause puis reprise', () {
      final partie = creerPartie(donneesDeTest(), niveau: Niveau.n3)
        ..commencerPartie()
        ..choisirPari(true)
        ..validerPari()
        ..reveler('TROUPE');
      expect(partie.chronoEnPause, isTrue);
      partie.reprendreChrono();
      expect(partie.chronoEnPause, isFalse);
      partie.dispose();
    });

    test('la pause ne compte pas dans le bonus de vitesse', () {
      final horloge = HorlogeDeTest();
      final partie = creerPartie(donneesDeTest(),
          niveau: Niveau.n3, horloge: horloge)
        ..commencerPartie()
        ..choisirPari(true)
        ..validerPari();
      horloge.avancer(const Duration(seconds: 10));
      poser(partie, 'POUTRE');
      horloge.avancer(const Duration(seconds: 120)); // lecture
      poser(partie, 'TOUPER');
      // 10 s de recherche utile : premier tiers du chrono (30 s) → Éclair.
      expect(partie.journal.single.duree, const Duration(seconds: 10));
      expect(partie.score,
          partie.scoreSansVitesse + (partie.scoreSansVitesse * 0.30).round());
    });

    test('pas de pause sans chrono', () {
      final partie = creerPartie(donneesDeTest())
        ..commencerPartie()
        ..choisirPari(true)
        ..validerPari();
      poser(partie, 'POUTRE');
      expect(partie.chronoEnPause, isFalse);
    });

    test('bonus de vitesse : +30 % au 1er tiers, +15 % au 2e, rien ensuite', () {
      for (final (secondes, bonus) in [(20, 0.30), (50, 0.15), (80, 0.0)]) {
        final horloge = HorlogeDeTest();
        final partie = creerPartie(donneesDeTest(anagrammes: const ['POUTRE']),
            niveau: Niveau.n3, horloge: horloge)
          ..commencerPartie()
          ..choisirPari(true)
          ..validerPari();
        horloge.avancer(Duration(seconds: secondes));
        poser(partie, 'POUTRE');
        const gain = 10 + 15 + 10;
        expect(partie.scoreSansVitesse, gain, reason: '$secondes s');
        expect(partie.score, gain + (gain * bonus).round(), reason: '$secondes s');
        partie.dispose();
      }
    });

    test('le bonus de vitesse se calcule sur le gain net, indices déduits', () {
      final partie = creerPartie(donneesDeTest(anagrammes: const ['POUTRE']),
          niveau: Niveau.n3)
        ..commencerPartie()
        ..choisirPari(true)
        ..validerPari()
        ..demanderIndice(); // −5
      poser(partie, 'POUTRE');
      expect(partie.scoreSansVitesse, 35 - 5);
      expect(partie.score, 30 + (30 * 0.30).round());
    });

    test('un bon « non » sur un piège au chrono : +30 % de vitesse', () {
      final partie = creerPartie(donneesDeTest(anagrammes: const []),
          niveau: Niveau.n3)
        ..commencerPartie()
        ..choisirPari(false)
        ..validerPari();
      expect(partie.scoreSansVitesse, 30);
      expect(partie.score, 30 + 9);
    });

    test('pas de bonus de vitesse sans chrono', () {
      final partie = creerPartie(donneesDeTest(anagrammes: const ['POUTRE']))
        ..commencerPartie()
        ..choisirPari(true)
        ..validerPari();
      poser(partie, 'POUTRE');
      expect(partie.score, partie.scoreSansVitesse);
    });
  });

  group('La partie', () {
    test('cinq manches, puis le bilan et le record', () {
      final stockage = StockageMemoire();
      final partie = creerPartie(chargerVraiesDonnees(), stockage: stockage)..commencerPartie();
      for (var m = 1; m <= 5; m++) {
        expect(partie.manche, m);
        final aDesAnagrammes = !partie.courant.estPiege;
        partie
          ..choisirPari(aDesAnagrammes)
          ..validerPari();
        if (aDesAnagrammes) {
          for (final a in partie.courant.anagrammes) {
            poser(partie, a);
          }
        }
        expect(partie.phase, Phase.terminee);
        expect(partie.derniereManche, m == 5);
        partie.suivant();
      }
      expect(partie.vue, Vue.bilan);
      expect(partie.journal, hasLength(5));
      expect(partie.journal.every((j) => j.pariJuste == true), isTrue);
      expect(partie.journal.fold<int>(0, (s, j) => s + j.points), partie.score);
      expect(partie.nouveauRecord, isTrue);
      expect(stockage.lireRecord(Niveau.n1), partie.score);

      // Rejouer : le record précédent devient celui à battre.
      final record = partie.score;
      partie.commencerPartie();
      expect(partie.score, 0);
      expect(partie.manche, 1);
      expect(partie.recordAvantPartie, record);
      expect(partie.nouveauRecord, isFalse);
    });

    test('un record par niveau', () {
      final stockage = StockageMemoire(niveauDebloque: 10)
        ..ecrireRecord(Niveau.n9, 420);
      final partie = creerPartie(chargerVraiesDonnees(), stockage: stockage);
      expect(partie.record, 0);
      partie.choisirNiveau(Niveau.n9);
      expect(partie.record, 420);
      expect(stockage.dernierNiveau, Niveau.n9);
    });

    test('quitter ramène à l\'accueil et arrête le chrono', () {
      fakeAsync((async) {
        final partie = creerPartie(
          donneesDeTest(),
          niveau: Niveau.n9,
          horloge: HorlogeDeTest(),
        )..commencerPartie();
        partie
          ..choisirPari(true)
          ..choisirNombre(1)
          ..validerPari();
        partie.quitter();
        expect(partie.vue, Vue.accueil);
        expect(partie.secondesRestantes, isNull);
        expect(async.pendingTimers, isEmpty);
      });
    });
  });

  group('La progression', () {
    /// Joue une partie entière, en trouvant tout ou en ratant tout.
    void jouer(PartieController partie, {required bool reussir}) {
      partie.commencerPartie();
      while (partie.vue == Vue.jeu) {
        final aDesAnagrammes = !partie.courant.estPiege;
        partie.choisirPari(reussir == aDesAnagrammes);
        if (partie.demandeCombien) {
          partie.choisirNombre(partie.courant.anagrammes.length.clamp(1, 6));
        }
        partie.validerPari();
        if (reussir && !partie.finie) {
          for (final a in partie.courant.anagrammes) {
            poser(partie, a);
          }
        }
        if (!partie.finie) partie.abandonner();
        partie.suivant();
      }
    }

    test('au départ, seul le niveau 1 est ouvert', () {
      final partie = creerPartie(chargerVraiesDonnees(), stockage: StockageMemoire());
      expect(Niveau.values.where(partie.estDebloque), [Niveau.n1]);
      partie
        ..choisirNiveau(Niveau.n2)
        ..choisirCategorie(Categorie.competition);
      expect(partie.niveau, Niveau.n1);
    });

    test('l\'objectif atteint débloque le niveau suivant, une seule fois', () {
      final stockage = StockageMemoire();
      final partie = creerPartie(chargerVraiesDonnees(), stockage: stockage);

      jouer(partie, reussir: false);
      expect(partie.objectifAtteint, isFalse);
      expect(stockage.niveauDebloque, 1);

      jouer(partie, reussir: true);
      // Niveau 1 : cinq mots à une anagramme, 35 points chacun ; objectif 50 %.
      expect(partie.objectif, 88);
      expect(partie.niveauGagne, Niveau.n2);
      expect(stockage.niveauDebloque, 2);

      jouer(partie, reussir: true);
      expect(partie.niveauGagne, isNull);
      expect(stockage.niveauDebloque, 2);
    });

    test('choisir une catégorie prend son plus haut niveau ouvert', () {
      final partie = creerPartie(chargerVraiesDonnees(),
          stockage: StockageMemoire(niveauDebloque: 7));
      partie.choisirCategorie(Categorie.competition);
      expect(partie.niveau, Niveau.n6);
      partie.choisirCategorie(Categorie.entrainement);
      expect(partie.niveau, Niveau.n7);
    });

    test('le temps de recherche est mesuré en compétition seulement', () {
      for (final (niveau, attendu) in [
        (Niveau.n3, const Duration(seconds: 12)),
        (Niveau.n1, null),
      ]) {
        final horloge = HorlogeDeTest();
        final partie = creerPartie(donneesDeTest(),
            niveau: niveau, horloge: horloge)
          ..commencerPartie()
          ..choisirPari(true)
          ..validerPari();
        horloge.avancer(const Duration(seconds: 12));
        partie.abandonner();
        expect(partie.journal.single.duree, attendu);
        expect(partie.tempsTotal, attendu ?? Duration.zero);
        partie.dispose();
      }
    });
  });
}
