# Journal des versions

Les versions de Balamo, de la plus récente à la plus ancienne.

- **Nom de version** : le numéro affiché aux joueurs (`versionName`).
- **Code de version** : le numéro de build, unique à chaque envoi sur le Play Store (`versionCode`).

Les deux se règlent dans `pubspec.yaml` (`version: nom+code`).

| Nom | Code | Envoi sur le Play Store | État sur le Play Store |
| --- | --- | --- | --- |
| 1.0.1 | 3 | Pas encore envoyé | À publier |
| 1.0.1 | 2 | 20 novembre 2026 | Inactif |
| 1.0.0 | 1 | 19 novembre 2026 | Actif |

États relevés dans la Play Console le 26 novembre 2026.

## 1.0.1 (code 3)

Pas encore envoyé.

### Notes de version pour le Play Store

À coller dans la Play Console, une langue par balise (500 caractères maximum chacune, balises comprises).

```text
<fr-FR>
• 10 niveaux, entre Entraînement et Compétition, à débloquer en atteignant un objectif de score.
• Classement en ligne : championnat de la semaine et records, avec ton pseudo.
• Nouveau barème : pari à échelle, jeton Coup sûr, indices plus chers, étoiles, bonus de vitesse.
• Chrono en pause pendant la lecture d'un mot.
• Près de 69 000 mots, dont 90 % avec une définition.
• Parties de 5 mots.
Attention : tout le monde repart au niveau 1 et les anciens records sont remis à zéro.
</fr-FR>
<en-US>
• 10 levels, split between Training and Competition, unlocked by reaching a score goal.
• Online leaderboard: weekly championship and all-time records, with your own username.
• New scoring: tiered bets, Sure Thing token, pricier hints, stars, speed bonus.
• The timer pauses while you read a word.
• Nearly 69,000 words, 90% of them with a definition.
• Games of 5 words.
Heads up: everyone restarts at level 1 and old records are reset.
</en-US>
```

### Modifié

- Les trois niveaux (facile, intermédiaire, expert) laissent place à 10 niveaux, en deux catégories : entraînement (1, 2, 4, 5, 7, 8) et compétition (3, 6, 9, 10).
- Nouvel accueil : deux carrés Entraînement et Compétition, et une barre des niveaux.
- Une partie compte toujours 5 mots (le choix 5 ou 10 manches disparaît).
- Nouveaux mots : environ 69 000 mots issus des listes C1 à C5 remplacent les 104 précédents. Environ 90 % ont une définition ; une partie seulement a une étymologie complète, le reste s'ajoute au fil des versions.
- Le tirage respecte les longueurs, les degrés et le nombre d'anagrammes de chaque niveau.
- Pièges, prix et nombre d'indices, chrono et multiplicateur propres à chaque niveau. Le niveau 8 accepte jusqu'à 3 anagrammes.
- Nouveau barème : le score d'un mot ne descend jamais sous zéro, un nombre exact d'anagrammes rapporte 30 points (au lieu de s'ajouter aux 10 du pari), et la question « Combien ? » propose 1, 2 ou 3 et plus.
- Les indices coûtent de plus en plus cher au fil d'un même mot, et ne sont plus refusés faute de points.
- Les étoiles (1, 2 ou 3) et l'objectif de déblocage se calculent sans le bonus de vitesse ; le record, lui, le garde.
- Les records des anciens niveaux ne sont pas repris.

### Ajouté

- Import des définitions et étymologies depuis un fichier CSV, pour compléter le dictionnaire.
- Déblocage du niveau suivant en atteignant un objectif de score.
- En compétition, temps de recherche mesuré par manche et affiché au bilan.
- **Classement en ligne** (Supabase) pour les niveaux de Compétition : championnat de la semaine, remis à zéro chaque lundi, et records de tous les temps, niveau par niveau. L'écran s'ouvre depuis l'accueil et depuis le bilan ; le score part automatiquement en fin de partie, avec un bouton « Réessayer » s'il n'a pas pu être envoyé.
- **Pseudo** unique, demandé au lancement de la première partie de Compétition (« Plus tard » permet de jouer sans). Il se change ensuite depuis le classement, et le joueur peut supprimer son compte et ses scores.
- **Pari à échelle** (0, 1, 2 ou 3 et plus anagrammes) dès le niveau 4, et **jeton Coup sûr** aux niveaux 7 à 10 : un par partie, il double un pari juste et se perd sur un pari faux.
- **Délai de pari** : 10 secondes aux niveaux 3 à 8, 8 secondes aux niveaux 9 et 10 ; passé ce délai, le pari n'est pas joué.
- **Bonus de vitesse** en compétition : +30 % du gain du mot dans le premier tiers du chrono, +15 % dans le deuxième.
- **Chrono en pause** pendant la lecture d'un mot trouvé ; il repart au premier geste.
- **Fiches d'étymologie complètes** pour 613 mots : définition, voyage du mot en étapes, « À retenir » et sources.
- **Définitions et étymologies du Wiktionnaire** (licence CC BY-SA 4.0) : formes conjuguées et accordées (environ 95 000), plus environ 30 000 mots, ainsi que 740 mots rédigés à la main. Tout ce qui est importé est marqué « à relire ». Environ 13 800 mots n'ont encore aucun texte, surtout en C5.

### Compilation et diffusion

- Ajout du workflow GitHub Actions **Build AAB**, à lancer à la main, qui compile et signe l'App Bundle.
- Le workflow contrôle le keystore (lisibilité, alias, empreinte) et affiche un message clair en cas d'erreur.
- Permission Android `INTERNET` ajoutée au manifeste principal : sans elle, une version publiée ne pouvait pas joindre le classement.
- Code de version porté à 3.

### À faire avant l'envoi

- Ajouter dans l'application un écran de crédits qui cite le Wiktionnaire (CC BY-SA 4.0) ; la source est déjà décrite dans `docs/sources.md`.
- Appliquer les migrations de `supabase/migrations/` sur le projet Supabase et activer « Allow anonymous sign-ins » (voir `docs/06-classement.md`).
- Mettre à jour le formulaire « Sécurité des données » du Play Store et la politique de confidentialité : le pseudo et les scores sont désormais collectés.

## 1.0.1 (code 2)

Envoyé le 20 novembre 2026.

### Modifié

- Les indices sont désormais disponibles aux trois niveaux, et non plus seulement en facile. Un indice coûte 5 points en facile, 10 en intermédiaire et 15 en expert.
- En expert, la carte du niveau affiche à la fois le chrono et le coût d'un indice.
- La feuille des règles ne précise plus les niveaux sur la ligne des indices.

### Corrigé

- L'application n'est plus réservée par le Play Store aux appareils qui déclarent un écran portrait : elle reste proposée sur les tablettes et les Chromebooks.

## 1.0.0 (code 1)

Envoyé le 19 novembre 2026. Première version.

### Ajouté

- Jeu d'anagrammes et d'étymologie en trois temps : le pari, la recherche, la révélation.
- Trois niveaux : facile, intermédiaire et expert (chrono de 90 secondes).
- Indices en facile, score et record.
- Bruitages et musique d'ambiance, désactivables depuis l'accueil.
- Fonctionnement hors ligne, sans compte ni publicité.
- Identifiant Android `fr.balamo.game` et signature avec la clé d'envoi.
