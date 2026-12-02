import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../logic/classement_controller.dart';
import '../screens/ecran_classement.dart';
import '../theme/couleurs.dart';
import '../theme/typo.dart';

/// Au bilan d'une partie classée : où en est l'envoi du score, un bouton pour
/// le renvoyer s'il a échoué, et l'accès au classement.
class EnvoiClassement extends StatelessWidget {
  const EnvoiClassement({super.key});

  @override
  Widget build(BuildContext context) {
    final classement = context.watch<ClassementController>();
    final c = context.couleurs;
    final (texte, couleur) = switch (classement.envoi) {
      EtatEnvoi.aucun => ('', c.encreDouce),
      EtatEnvoi.enCours => ('Envoi de ton score au classement…', c.encreDouce),
      EtatEnvoi.envoye => ('Score envoyé au classement.', c.ok),
      EtatEnvoi.echec => (
        'Score non envoyé. ${classement.messageEnvoi}',
        c.non,
      ),
    };

    return Row(
      children: [
        Expanded(
          child: Text(
            texte,
            style: Typo.ui(16, couleur: couleur, graisse: FontWeight.w700),
          ),
        ),
        if (classement.envoi == EtatEnvoi.echec)
          TextButton(
            onPressed: classement.reessayerEnvoi,
            child: const Text('Réessayer'),
          ),
        TextButton.icon(
          onPressed: () => ouvrirClassement(context),
          icon: const Icon(Icons.leaderboard_outlined, size: 20),
          label: const Text('Classement'),
        ),
      ],
    );
  }
}
