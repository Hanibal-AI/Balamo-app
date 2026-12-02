import 'package:flutter/foundation.dart';

import '../models/niveau.dart';
import '../models/score_partie.dart';
import '../services/classement.dart';
import '../services/stockage.dart';

/// Où en est l'envoi du score de la dernière partie classée.
enum EtatEnvoi { aucun, enCours, envoye, echec }

/// Où en est la lecture du classement affiché.
enum EtatLecture { chargement, pret, echec }

/// État du classement en ligne : l'envoi du score en fin de partie, le
/// classement affiché (niveau et période choisis) et le pseudo du joueur.
/// Aucun widget ici : l'interface lit cet état et appelle ses méthodes.
class ClassementController extends ChangeNotifier {
  ClassementController(this._service, this._stockage);

  /// Classement qui n'accède à aucun serveur (tests, jeu hors ligne).
  ClassementController.indisponible()
    : this(const ClassementIndisponible(), StockageMemoire());

  final Classement _service;
  final Stockage _stockage;

  /// Clé du réglage « le joueur a choisi son pseudo ». Tant qu'il n'est pas
  /// posé, aucun profil n'existe côté serveur (sauf si un score a été envoyé
  /// sans pseudo choisi : le serveur en a alors attribué un provisoire).
  static const String _clePseudoChoisi = 'pseudo-choisi';

  // --------------------------------------------------------- envoi du score

  EtatEnvoi _envoi = EtatEnvoi.aucun;
  ScorePartie? _enAttente;
  String _messageEnvoi = '';

  EtatEnvoi get envoi => _envoi;

  /// Pourquoi le dernier envoi a échoué (vide sinon).
  String get messageEnvoi => _messageEnvoi;

  /// Envoie le score d'une partie terminée. Sans effet pour un niveau non
  /// classé.
  Future<void> envoyer(ScorePartie partie) {
    if (!partie.niveau.estClasse) return Future.value();
    _enAttente = partie;
    return _envoyerEnAttente();
  }

  /// Renvoie le score qui n'est pas parti (réseau coupé, par exemple).
  Future<void> reessayerEnvoi() {
    final rienAEnvoyer = _enAttente == null || _envoi == EtatEnvoi.enCours;
    if (rienAEnvoyer) return Future.value();
    return _envoyerEnAttente();
  }

  Future<void> _envoyerEnAttente() async {
    final partie = _enAttente!;
    _envoi = EtatEnvoi.enCours;
    _messageEnvoi = '';
    notifyListeners();
    try {
      await _service.envoyerScore(
        niveau: partie.niveau,
        score: partie.score,
        etoiles: partie.etoiles,
      );
      _enAttente = null;
      _envoi = EtatEnvoi.envoye;
    } on ErreurClassement catch (e) {
      _envoi = EtatEnvoi.echec;
      _messageEnvoi = e.message;
    }
    notifyListeners();
  }

  // ------------------------------------------------------ classement affiché

  Niveau _niveau = Niveau.classes.first;
  Periode _periode = Periode.semaine;
  EtatLecture _lecture = EtatLecture.chargement;
  List<LigneClassement> _lignes = const [];
  String _messageLecture = '';

  /// Numéro de la dernière lecture demandée : une réponse tardive d'un choix
  /// précédent est ignorée.
  int _numeroLecture = 0;

  Niveau get niveau => _niveau;
  Periode get periode => _periode;
  EtatLecture get lecture => _lecture;
  List<LigneClassement> get lignes => _lignes;
  String get messageLecture => _messageLecture;

  /// Le joueur est-il dans la liste affichée ? Sinon il n'a pas encore joué.
  bool get estClasse => _lignes.any((l) => l.estMoi);

  /// À l'ouverture de l'écran : se place sur [niveauPrefere] s'il est classé
  /// (le niveau que le joueur vient de jouer), puis charge le classement.
  Future<void> ouvrir({Niveau? niveauPrefere}) {
    if (niveauPrefere != null && niveauPrefere.estClasse) {
      _niveau = niveauPrefere;
    }
    if (pseudoChoisi) chargerPseudo();
    return charger();
  }

  void choisirNiveau(Niveau niveau) {
    if (niveau == _niveau || !niveau.estClasse) return;
    _niveau = niveau;
    charger();
  }

  void choisirPeriode(Periode periode) {
    if (periode == _periode) return;
    _periode = periode;
    charger();
  }

  /// (Re)lit le classement du niveau et de la période choisis.
  Future<void> charger() async {
    final numero = ++_numeroLecture;
    _lecture = EtatLecture.chargement;
    notifyListeners();
    try {
      final lignes = await _service.lire(_niveau, _periode);
      if (numero != _numeroLecture) return;
      _lignes = lignes;
      _lecture = EtatLecture.pret;
    } on ErreurClassement catch (e) {
      if (numero != _numeroLecture) return;
      _messageLecture = e.message;
      _lecture = EtatLecture.echec;
    }
    notifyListeners();
  }

  // ------------------------------------------------------------------ pseudo

  String? _pseudo;

  /// Le pseudo du joueur, connu après [chargerPseudo].
  String? get pseudo => _pseudo;

  /// Le joueur a-t-il choisi son pseudo ? Il le fait en lançant sa première
  /// partie de Compétition ; avant, le classement ne lui en donne aucun.
  bool get pseudoChoisi =>
      _stockage.lireReglage(_clePseudoChoisi, parDefaut: false);

  Future<void> chargerPseudo() async {
    try {
      _pseudo = await _service.monPseudo();
      notifyListeners();
    } on ErreurClassement {
      // Le classement affiche déjà son erreur ; le pseudo reste inconnu.
    }
  }

  /// Change le pseudo, puis relit le classement où il apparaît. Les erreurs
  /// ([PseudoPris], [PseudoInvalide]) sont renvoyées à l'appelant, qui les
  /// montre dans le champ de saisie.
  Future<void> changerPseudo(String pseudo) async {
    _pseudo = await _service.changerPseudo(pseudo);
    await _stockage.ecrireReglage(_clePseudoChoisi, true);
    notifyListeners();
    await charger();
  }

  /// Efface le compte du joueur et ses scores.
  Future<void> supprimerCompte() async {
    await _service.supprimerCompte();
    _pseudo = null;
    await _stockage.ecrireReglage(_clePseudoChoisi, false);
    _lignes = const [];
    _enAttente = null;
    _envoi = EtatEnvoi.aucun;
    await charger();
  }
}
