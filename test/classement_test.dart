import 'dart:async';

import 'package:balamo/logic/classement_controller.dart';
import 'package:balamo/logic/partie_controller.dart';
import 'package:balamo/models/etat_manche.dart';
import 'package:balamo/models/niveau.dart';
import 'package:balamo/models/score_partie.dart';
import 'package:balamo/services/classement.dart';
import 'package:balamo/services/stockage.dart';
import 'package:balamo/app.dart';
import 'package:material_ui/material_ui.dart' show TextField;
import 'package:flutter_test/flutter_test.dart';

import 'aides.dart';
import 'polices.dart';

/// Classement en mémoire : enregistre les envois et peut être mis en panne.
class ClassementDeTest implements Classement {
  final List<({Niveau niveau, int score})> envois = [];
  List<LigneClassement> lignes = const [];
  bool enPanne = false;
  String pseudo = 'Joueur0001';

  /// Si renseigné, `lire` attend ce signal avant de répondre.
  Completer<void>? barriere;

  @override
  Future<String> monPseudo() async => pseudo;

  @override
  Future<String> changerPseudo(String nouveau) async {
    if (!Classement.formatPseudo.hasMatch(nouveau)) {
      throw const PseudoInvalide();
    }
    if (nouveau == 'Zoé') throw const PseudoPris();
    return pseudo = nouveau;
  }

  @override
  Future<void> envoyerScore({
    required Niveau niveau,
    required int score,
    required int etoiles,
  }) async {
    if (enPanne) throw const ErreurClassement('Hors ligne.');
    envois.add((niveau: niveau, score: score));
  }

  @override
  Future<List<LigneClassement>> lire(Niveau niveau, Periode periode) async {
    // Les lignes sont figées à l'appel : une réponse lente garde son contenu.
    final reponse = lignes;
    await barriere?.future;
    if (enPanne) throw const ErreurClassement('Hors ligne.');
    return reponse;
  }

  @override
  Future<void> supprimerCompte() async {}
}

const _partie = (niveau: Niveau.n6, score: 420, etoiles: 2);

void main() {
  setUpAll(chargerPolices);

  group('format du pseudo', () {
    test('accepte lettres accentuées, chiffres, tiret et souligné', () {
      for (final pseudo in ['Zoé', 'Jean-Luc_7', 'abc', 'A' * 16]) {
        expect(
          Classement.formatPseudo.hasMatch(pseudo),
          isTrue,
          reason: pseudo,
        );
      }
    });

    test('refuse trop court, trop long, espaces et symboles', () {
      for (final pseudo in ['ab', 'A' * 17, 'a b', 'bob!', '']) {
        expect(
          Classement.formatPseudo.hasMatch(pseudo),
          isFalse,
          reason: pseudo,
        );
      }
    });
  });

  group('niveaux classés', () {
    test('seule la Compétition est classée', () {
      expect(Niveau.classes, [Niveau.n3, Niveau.n6, Niveau.n9, Niveau.n10]);
    });
  });

  group('envoi du score', () {
    test("un niveau d'entraînement n'est pas envoyé", () async {
      final service = ClassementDeTest();
      final classement = ClassementController(service, StockageMemoire());
      await classement.envoyer((niveau: Niveau.n2, score: 90, etoiles: 1));
      expect(service.envois, isEmpty);
      expect(classement.envoi, EtatEnvoi.aucun);
    });

    test('un niveau de compétition est envoyé', () async {
      final service = ClassementDeTest();
      final classement = ClassementController(service, StockageMemoire());
      await classement.envoyer(_partie);
      expect(service.envois, [(niveau: Niveau.n6, score: 420)]);
      expect(classement.envoi, EtatEnvoi.envoye);
    });

    test("un échec garde le score, qu'on renvoie ensuite", () async {
      final service = ClassementDeTest()..enPanne = true;
      final classement = ClassementController(service, StockageMemoire());
      await classement.envoyer(_partie);
      expect(classement.envoi, EtatEnvoi.echec);
      expect(classement.messageEnvoi, 'Hors ligne.');

      service.enPanne = false;
      await classement.reessayerEnvoi();
      expect(classement.envoi, EtatEnvoi.envoye);
      expect(service.envois, [(niveau: Niveau.n6, score: 420)]);
    });

    test('une fois envoyé, rien ne repart au « réessayer »', () async {
      final service = ClassementDeTest();
      final classement = ClassementController(service, StockageMemoire());
      await classement.envoyer(_partie);
      await classement.reessayerEnvoi();
      expect(service.envois, hasLength(1));
    });
  });

  group('partie terminée', () {
    test("le score d'une partie de compétition part au classement", () {
      final recus = <ScorePartie>[];
      final partie = creerPartie(donneesDeTest(), niveau: Niveau.n3)
        ..surPartieClassee = recus.add;
      addTearDown(partie.dispose);
      _jouerJusquAuBilan(partie);
      expect(recus, [
        (niveau: Niveau.n3, score: partie.score, etoiles: partie.etoiles),
      ]);
    });

    test("une partie d'entraînement ne part pas", () {
      final recus = <ScorePartie>[];
      final partie = creerPartie(donneesDeTest(), niveau: Niveau.n2)
        ..surPartieClassee = recus.add;
      addTearDown(partie.dispose);
      _jouerJusquAuBilan(partie);
      expect(recus, isEmpty);
    });
  });

  group('lecture du classement', () {
    test('charge les lignes du niveau choisi', () async {
      final service = ClassementDeTest()
        ..lignes = const [
          LigneClassement(rang: 1, pseudo: 'Zoé', score: 500, estMoi: false),
          LigneClassement(rang: 2, pseudo: 'Moi', score: 400, estMoi: true),
        ];
      final classement = ClassementController(service, StockageMemoire());
      await classement.ouvrir(niveauPrefere: Niveau.n9);
      expect(classement.niveau, Niveau.n9);
      expect(classement.lecture, EtatLecture.pret);
      expect(classement.lignes, hasLength(2));
      expect(classement.estClasse, isTrue);
    });

    test('un niveau non classé ne change pas le niveau affiché', () async {
      final classement = ClassementController(ClassementDeTest(), StockageMemoire());
      await classement.ouvrir(niveauPrefere: Niveau.n2);
      expect(classement.niveau, Niveau.n3);
    });

    test('une erreur est affichée, puis relue', () async {
      final service = ClassementDeTest()..enPanne = true;
      final classement = ClassementController(service, StockageMemoire());
      await classement.charger();
      expect(classement.lecture, EtatLecture.echec);
      expect(classement.messageLecture, 'Hors ligne.');

      service.enPanne = false;
      await classement.charger();
      expect(classement.lecture, EtatLecture.pret);
    });

    test("la réponse d'un choix périmé est ignorée", () async {
      final barriere = Completer<void>();
      final service = ClassementDeTest()
        ..barriere = barriere
        ..lignes = const [
          LigneClassement(rang: 1, pseudo: 'Tardif', score: 1, estMoi: false),
        ];
      final classement = ClassementController(service, StockageMemoire());
      final premiere = classement.charger();
      service
        ..lignes = const []
        ..barriere = null;
      await classement.charger();
      // La première lecture, plus lente, finit après la seconde.
      barriere.complete();
      await premiere;
      expect(classement.lignes, isEmpty);
    });
  });

  group('pseudo', () {
    test("le pseudo n'est pas choisi au départ, et le classement n'en crée pas", () async {
      final classement = ClassementController(ClassementDeTest(), StockageMemoire());
      expect(classement.pseudoChoisi, isFalse);
      await classement.ouvrir();
      expect(classement.pseudo, isNull);
      expect(classement.pseudoChoisi, isFalse);
    });

    test("un pseudo choisi est retenu, puis relu à l'ouverture", () async {
      final stockage = StockageMemoire();
      final classement = ClassementController(ClassementDeTest(), stockage);
      await classement.changerPseudo('Balamo_42');
      expect(classement.pseudoChoisi, isTrue);

      final apresRedemarrage = ClassementController(ClassementDeTest()..pseudo = 'Balamo_42', stockage);
      await apresRedemarrage.ouvrir();
      expect(apresRedemarrage.pseudo, 'Balamo_42');
    });

    test('supprimer le compte redemande un pseudo', () async {
      final classement = ClassementController(ClassementDeTest(), StockageMemoire());
      await classement.changerPseudo('Balamo_42');
      await classement.supprimerCompte();
      expect(classement.pseudoChoisi, isFalse);
    });

    test('le nouveau pseudo est gardé', () async {
      final classement = ClassementController(ClassementDeTest(), StockageMemoire());
      await classement.changerPseudo('Balamo_42');
      expect(classement.pseudo, 'Balamo_42');
    });

    test('un pseudo pris est refusé : rien ne change', () async {
      final classement = ClassementController(ClassementDeTest(), StockageMemoire());
      await expectLater(
        classement.changerPseudo('Zoé'),
        throwsA(isA<PseudoPris>()),
      );
      expect(classement.pseudo, isNull);
      expect(classement.pseudoChoisi, isFalse);
    });
  });

  group('écrans', () {
    testWidgets(
      "le bouton de l'accueil ouvre le classement et montre le joueur",
      (tester) async {
        tailleTelephone(tester);
        final service = ClassementDeTest()
          ..lignes = const [
            LigneClassement(rang: 1, pseudo: 'Zoé', score: 500, estMoi: false),
            LigneClassement(rang: 7, pseudo: 'Moi', score: 120, estMoi: true),
          ];
        final partie = creerPartie(chargerVraiesDonnees());
        addTearDown(partie.dispose);
        await tester.pumpWidget(
          BalamoApp(partie: partie, classement: ClassementController(service, StockageMemoire())),
        );
        await tester.pumpAndSettle();

        await _ouvrirClassement(tester);

        expect(find.text('Zoé'), findsOneWidget);
        expect(find.text('Moi'), findsOneWidget);
        expect(
          find.text('⋮'),
          findsOneWidget,
          reason: 'le joueur est classé plus bas',
        );
        expect(find.textContaining('première partie de Compétition'), findsOneWidget);
      },
    );

    testWidgets('la première partie de Compétition demande le pseudo, puis démarre', (tester) async {
      tailleTelephone(tester);
      final classement = ClassementController(ClassementDeTest(), StockageMemoire());
      final partie = creerPartie(donneesDeTest(), niveau: Niveau.n3);
      addTearDown(partie.dispose);
      await tester.pumpWidget(BalamoApp(partie: partie, classement: classement));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Commencer la partie'));
      await tester.pumpAndSettle();
      expect(find.text('Choisis ton pseudo'), findsOneWidget);
      expect(partie.vue, Vue.accueil, reason: 'la partie attend le pseudo');

      await tester.enterText(find.byType(TextField), 'Balamo_42');
      await tester.tap(find.text('Valider'));
      await tester.pumpAndSettle();
      expect(partie.vue, Vue.jeu);
      expect(classement.pseudo, 'Balamo_42');
    });

    testWidgets('un pseudo pris reste affiché dans la fenêtre, sans lancer la partie', (tester) async {
      tailleTelephone(tester);
      final partie = creerPartie(donneesDeTest(), niveau: Niveau.n3);
      addTearDown(partie.dispose);
      await tester.pumpWidget(BalamoApp(
        partie: partie,
        classement: ClassementController(ClassementDeTest(), StockageMemoire()),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Commencer la partie'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Zoé');
      await tester.tap(find.text('Valider'));
      await tester.pumpAndSettle();

      expect(find.text('Ce pseudo est déjà pris.'), findsOneWidget);
      expect(partie.vue, Vue.accueil);
    });

    testWidgets('« Plus tard » lance la partie sans pseudo', (tester) async {
      tailleTelephone(tester);
      final classement = ClassementController(ClassementDeTest(), StockageMemoire());
      final partie = creerPartie(donneesDeTest(), niveau: Niveau.n3);
      addTearDown(partie.dispose);
      await tester.pumpWidget(BalamoApp(partie: partie, classement: classement));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Commencer la partie'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Plus tard'));
      await tester.pumpAndSettle();

      expect(partie.vue, Vue.jeu);
      expect(classement.pseudoChoisi, isFalse);
    });

    testWidgets("l'entraînement ne demande aucun pseudo", (tester) async {
      tailleTelephone(tester);
      final partie = creerPartie(donneesDeTest(), niveau: Niveau.n2);
      addTearDown(partie.dispose);
      await tester.pumpWidget(BalamoApp(partie: partie));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Commencer la partie'));
      await tester.pumpAndSettle();

      expect(find.text('Choisis ton pseudo'), findsNothing);
      expect(partie.vue, Vue.jeu);
    });

    testWidgets('le classement hors ligne propose de réessayer', (
      tester,
    ) async {
      tailleTelephone(tester);
      final partie = creerPartie(chargerVraiesDonnees());
      addTearDown(partie.dispose);
      await tester.pumpWidget(BalamoApp(partie: partie));
      await tester.pumpAndSettle();

      await _ouvrirClassement(tester);

      expect(find.text('Réessayer'), findsOneWidget);
    });
  });
}

/// Fait défiler l'accueil jusqu'au bouton « Classement », puis le touche.
Future<void> _ouvrirClassement(WidgetTester tester) async {
  final bouton = find.text('Classement');
  await tester.scrollUntilVisible(bouton, 200);
  // Construit par le défilement, le bouton peut encore être sous le pied.
  await tester.ensureVisible(bouton);
  await tester.pumpAndSettle();
  await tester.tap(bouton);
  await tester.pumpAndSettle();
}

void _jouerJusquAuBilan(PartieController partie) {
  partie.commencerPartie();
  for (var m = 0; m < 5; m++) {
    partie
      ..choisirPari(true)
      ..validerPari();
    if (!partie.finie) partie.abandonner();
    partie.suivant();
  }
}
