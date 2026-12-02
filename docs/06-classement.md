# 06 · Classement en ligne

Deux classements par niveau de **Compétition** (3, 6, 9, 10), hébergés sur Supabase :

- **Cette semaine** : le meilleur score de chaque joueur depuis le lundi 00:00 (heure de Paris). Il repart de zéro chaque lundi.
- **Records** : le meilleur score de tous les temps.

Le score classé est celui de la partie, **bonus de vitesse compris**. Les niveaux d'Entraînement et le futur mode Serein n'y entrent pas.

## Le joueur

Aucun compte à créer : l'application ouvre une **connexion anonyme** au premier envoi. Le joueur n'a pas de pseudo avant la Compétition : en lançant sa **première partie de Compétition** (niveau 3 ou plus), une fenêtre lui demande de choisir son pseudo. Il est **unique** (le serveur refuse un pseudo déjà pris, sans tenir compte des majuscules) : 3 à 16 caractères, lettres, chiffres, `_`, `-`.

- « Plus tard » lance la partie quand même (utile hors ligne) ; la fenêtre revient à la partie de Compétition suivante. Si un score part entre-temps, le serveur lui a attribué un pseudo provisoire « Joueur4821 ».
- Le pseudo se change ensuite depuis l'écran Classement ; les scores suivent le joueur (c'est son identité, pas le pseudo, qui les porte).
- « Pseudo choisi » est un réglage local (`pseudo-choisi`, voir `ClassementController.pseudoChoisi`) : aucune migration n'a été nécessaire. Le joueur peut aussi supprimer son compte et ses scores depuis l'écran Classement.

Limite connue : l'identité vit dans l'appareil. Désinstaller l'app ou effacer ses données fait perdre le pseudo et les scores en ligne (les records locaux restent aussi dans l'appareil). Une liaison à un e-mail ou à un compte Google réglerait cela.

## Où est le code

| Rôle | Fichier |
| --- | --- |
| Base et règles de sécurité | `supabase/migrations/20261202000000_classement.sql` |
| Adresse du projet, clé publique | `lib/config/supabase_config.dart` |
| Contrat du service, erreurs | `lib/services/classement.dart` |
| Appels à Supabase | `lib/services/classement_supabase.dart` |
| État : envoi, lecture, pseudo | `lib/logic/classement_controller.dart` |
| Écran du classement | `lib/screens/ecran_classement.dart` |
| Envoi au bilan | `lib/widgets/envoi_classement.dart` |

`PartieController.surPartieClassee` signale la fin d'une partie classée ; `main.dart` la branche sur `ClassementController.envoyer`. Si Supabase ne démarre pas, le jeu reste jouable (`ClassementIndisponible`).

## Mise en place du serveur (une fois)

1. Tableau de bord Supabase > Authentication > Sign In / Providers : activer **Allow anonymous sign-ins**.
2. Appliquer `supabase/migrations/20261202000000_classement.sql` : en collant le fichier dans « SQL Editor », ou avec `supabase link --project-ref <ref>` puis `supabase db push`.
3. Lancer l'application : l'écran Classement doit s'ouvrir sans erreur.

### Migrations et mise en pause

Les migrations s'appliquent à la main (SQL Editor, ou `supabase db push`) : une migration appliquée ne se modifie plus, toute évolution de la base passe par un nouveau fichier daté. `20261202010000_ping.sql` crée `ping()`, appelable sans connexion, utile si on veut un appel planifié.

Le plan gratuit de Supabase met un projet en pause après 7 jours sans activité. Aucun cron ne l'empêche aujourd'hui : tant que les joueurs utilisent l'app, leurs requêtes comptent comme activité ; sinon, relancer le projet depuis le tableau de bord.

Pour viser un autre projet : `--dart-define=SUPABASE_URL=… --dart-define=SUPABASE_PUBLISHABLE_KEY=…`.

## Sécurité

- Seules l'adresse et la clé **publishable** sont dans l'application. Le mot de passe de la base et la clé *secret* n'y vont jamais.
- Les tables sont fermées (RLS sans politique, droits retirés) : tout passe par des fonctions SQL qui contrôlent leurs entrées.
- `envoyer_score` refuse un niveau non classé, un score au-dessus du plafond du niveau (`niveaux_classes`) et plus d'une partie toutes les 20 secondes.
- Ces garde-fous écartent les scores impossibles, pas un tricheur prudent : le client reste la source du score. Une vraie validation demanderait de rejouer la partie côté serveur.
- Les plafonds de `niveaux_classes` sont à recalculer si le barème (`regles.dart`) ou un niveau (`niveau.dart`) change.

## À faire

- Filtre de pseudos injurieux et signalement.
- Lien du compte à un e-mail, pour retrouver ses scores après une réinstallation.
- Mettre à jour le formulaire « Sécurité des données » du Play Store et la politique de confidentialité (pseudo et scores collectés).
- Mode Serein : classement séparé (voir la roadmap).
