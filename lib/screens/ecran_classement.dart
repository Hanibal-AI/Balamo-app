import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../logic/classement_controller.dart';
import '../logic/partie_controller.dart';
import '../models/niveau.dart';
import '../services/classement.dart';
import '../theme/couleurs.dart';
import '../theme/typo.dart';
import '../widgets/boutons.dart';
import '../widgets/en_tete.dart';
import 'mise_en_page.dart';

/// Ouvre le classement par-dessus l'écran en cours.
Future<void> ouvrirClassement(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const EcranClassement()));

/// Le championnat de la semaine et les records de tous les temps, niveau par
/// niveau, avec la place du joueur.
class EcranClassement extends StatefulWidget {
  const EcranClassement({super.key});

  @override
  State<EcranClassement> createState() => _EcranClassementState();
}

class _EcranClassementState extends State<EcranClassement> {
  @override
  void initState() {
    super.initState();
    // Après le premier affichage : le contrôleur prévient ses écouteurs, ce
    // qui est interdit pendant la construction de l'écran.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final niveau = context.read<PartieController>().niveau;
      context.read<ClassementController>().ouvrir(niveauPrefere: niveau);
    });
  }

  @override
  Widget build(BuildContext context) {
    final classement = context.watch<ClassementController>();
    final c = context.couleurs;

    return PageBalamo(
      corps: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          EnTete(
            compact: true,
            debut: IconButton(
              tooltip: 'Retour',
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          const SizedBox(height: 18),
          _Pseudo(classement: classement),
          const SizedBox(height: 18),
          const Etiquette('Classement'),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final periode in Periode.values) ...[
                if (periode != Periode.values.first) const SizedBox(width: 10),
                Expanded(
                  child: BoutonBalamo(
                    libelle: periode.libelle,
                    dense: true,
                    selectionne: classement.periode == periode,
                    onPressed: () => classement.choisirPeriode(periode),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 18),
          const Etiquette('Niveau'),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final niveau in Niveau.classes) ...[
                if (niveau != Niveau.classes.first) const SizedBox(width: 8),
                Expanded(
                  child: BoutonBalamo(
                    libelle: '${niveau.numero}',
                    dense: true,
                    selectionne: classement.niveau == niveau,
                    onPressed: () => classement.choisirNiveau(niveau),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${classement.niveau.titre} · ${_regle(classement.periode)}',
            style: Typo.ui(14.5, couleur: c.encreDouce),
          ),
          const SizedBox(height: 14),
          _Liste(classement: classement),
          const SizedBox(height: 28),
          const _SuppressionCompte(),
        ],
      ),
    );
  }

  static String _regle(Periode periode) => switch (periode) {
    Periode.semaine => 'remise à zéro chaque lundi',
    Periode.records => 'meilleur score de tous les temps',
  };
}

/// Le pseudo du joueur et le bouton pour le changer. Avant la première partie
/// de Compétition, il n'en a pas encore.
class _Pseudo extends StatelessWidget {
  const _Pseudo({required this.classement});

  final ClassementController classement;

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    final pseudo = classement.pseudo;
    if (!classement.pseudoChoisi) {
      return Text(
        'Tu choisiras ton pseudo en lançant ta première partie de Compétition.',
        style: Typo.ui(16.5, couleur: c.encreDouce),
      );
    }
    return Row(
      children: [
        Expanded(
          child: Text(
            pseudo == null
                ? 'Pseudo en cours de chargement…'
                : 'Tu joues sous le nom $pseudo',
            style: Typo.ui(17, couleur: c.encre, graisse: FontWeight.w700),
          ),
        ),
        TextButton(
          onPressed: pseudo == null
              ? null
              : () => choisirPseudo(context, actuel: pseudo),
          child: const Text('Changer'),
        ),
      ],
    );
  }
}

/// Ouvre la fenêtre de saisie du pseudo. Sans [actuel], c'est le premier choix
/// du joueur : il peut le remettre à plus tard et jouer quand même. Le pseudo
/// doit être unique : le serveur refuse un pseudo déjà pris.
Future<void> choisirPseudo(BuildContext context, {String? actuel}) =>
    showDialog<void>(
      context: context,
      builder: (_) => _DialogPseudo(actuel: actuel),
    );

class _DialogPseudo extends StatefulWidget {
  const _DialogPseudo({this.actuel});

  /// Pseudo à modifier ; `null` au premier choix.
  final String? actuel;

  bool get premierChoix => actuel == null;

  @override
  State<_DialogPseudo> createState() => _DialogPseudoState();
}

class _DialogPseudoState extends State<_DialogPseudo> {
  late final TextEditingController _saisie = TextEditingController(
    text: widget.actuel ?? '',
  );
  String? _erreur;
  bool _enCours = false;

  @override
  void dispose() {
    _saisie.dispose();
    super.dispose();
  }

  Future<void> _valider() async {
    final classement = context.read<ClassementController>();
    final navigateur = Navigator.of(context);
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    try {
      await classement.changerPseudo(_saisie.text.trim());
      navigateur.pop();
    } on ErreurClassement catch (e) {
      if (!mounted) return;
      setState(() {
        _erreur = e.message;
        _enCours = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.premierChoix ? 'Choisis ton pseudo' : 'Ton pseudo'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.premierChoix)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'Il apparaîtra dans le classement, et aucun autre joueur '
                'ne peut porter le même.',
              ),
            ),
          TextField(
            controller: _saisie,
            autofocus: true,
            maxLength: 16,
            enabled: !_enCours,
            decoration: InputDecoration(
              helperText: Classement.aideFormatPseudo,
              helperMaxLines: 2,
              errorText: _erreur,
            ),
            onSubmitted: (_) => _valider(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _enCours ? null : () => Navigator.of(context).pop(),
          child: Text(widget.premierChoix ? 'Plus tard' : 'Annuler'),
        ),
        FilledButton(
          onPressed: _enCours ? null : _valider,
          child: const Text('Valider'),
        ),
      ],
    );
  }
}

/// Le tableau, ou son état : chargement, erreur, personne encore classé.
class _Liste extends StatelessWidget {
  const _Liste({required this.classement});

  final ClassementController classement;

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    switch (classement.lecture) {
      case EtatLecture.chargement:
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Center(child: CircularProgressIndicator()),
        );
      case EtatLecture.echec:
        return Column(
          children: [
            Text(
              classement.messageLecture,
              textAlign: TextAlign.center,
              style: Typo.ui(16.5, couleur: c.non),
            ),
            const SizedBox(height: 12),
            BoutonBalamo(
              libelle: 'Réessayer',
              dense: true,
              onPressed: classement.charger,
            ),
          ],
        );
      case EtatLecture.pret:
        if (classement.lignes.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              "Personne n'a encore joué ce niveau. Sois le premier !",
              textAlign: TextAlign.center,
              style: Typo.ui(16.5, couleur: c.encreDouce),
            ),
          );
        }
        return Column(
          children: [
            for (var i = 0; i < classement.lignes.length; i++) ...[
              // Le joueur est classé plus bas que la liste affichée.
              if (i > 0 &&
                  classement.lignes[i].rang > classement.lignes[i - 1].rang + 1)
                Text('⋮', style: Typo.ui(18, couleur: c.encreDouce)),
              _Ligne(ligne: classement.lignes[i]),
            ],
          ],
        );
    }
  }
}

class _Ligne extends StatelessWidget {
  const _Ligne({required this.ligne});

  final LigneClassement ligne;

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    final graisse = ligne.estMoi ? FontWeight.w800 : FontWeight.w500;
    return Semantics(
      label:
          'Rang ${ligne.rang}, ${ligne.pseudo}, ${ligne.score} points'
          '${ligne.estMoi ? ', toi' : ''}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
        decoration: BoxDecoration(
          color: ligne.estMoi ? c.violettePale : null,
          borderRadius: BorderRadius.circular(10),
          border: Border(bottom: BorderSide(color: c.filet)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 38,
              child: Text(
                '${ligne.rang}',
                style: Typo.ui(17, couleur: c.encreDouce, graisse: graisse),
              ),
            ),
            Expanded(
              child: Text(
                ligne.pseudo,
                overflow: TextOverflow.ellipsis,
                style: Typo.ui(17.5, couleur: c.encre, graisse: graisse),
              ),
            ),
            Text(
              '${ligne.score}',
              style: Typo.ui(
                17.5,
                couleur: c.violette,
                graisse: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Droit à l'effacement : le joueur supprime son compte et tous ses scores.
class _SuppressionCompte extends StatelessWidget {
  const _SuppressionCompte();

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    return Align(
      child: TextButton(
        onPressed: () => _confirmer(context),
        child: Text(
          'Supprimer mon compte et mes scores',
          style: Typo.ui(14.5, couleur: c.encreDouce),
        ),
      ),
    );
  }

  Future<void> _confirmer(BuildContext context) async {
    final classement = context.read<ClassementController>();
    final messager = ScaffoldMessenger.of(context);
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer ton compte ?'),
        content: const Text(
          'Ton pseudo et tous tes scores seront effacés du classement. '
          'Tes records sur ce téléphone sont conservés.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirme != true) return;
    try {
      await classement.supprimerCompte();
      messager.showSnackBar(const SnackBar(content: Text('Compte supprimé.')));
    } on ErreurClassement catch (e) {
      messager.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}
