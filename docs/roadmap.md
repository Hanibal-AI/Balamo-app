# Roadmap

Ce qui reste à faire dans Balamo. Chaque tâche dit d'où elle vient, ce qu'elle demande et ce qu'il faut décider avant de la coder.

## À faire

### 1. L'indice d'origine

**Source :** fiche « Balamo, score et niveaux » (`docs/informations/`), section « Les indices ».

**Le besoin.** À partir du niveau 5, le joueur peut acheter un indice **Origine** à la place d'un indice lettre. Il affiche en une phrase d'où vient l'anagramme cachée : « vient du lin » pour LINGE dans LIGNE.

**Le prix.** Celui d'un deuxième indice du niveau :

| Niveaux | Prix de l'indice d'origine |
| --- | --- |
| 5 et 6 | 30 |
| 7 | 65 |
| 8 et 9 | 85 |
| 10 | 100 |

Pas d'indice d'origine aux niveaux 1 à 4. Il se paie comme les autres indices, sur le gain du mot en cours, sans jamais passer sous zéro.

**Ce qu'il faut construire :**

- [ ] **Les données.** Une phrase d'origine par anagramme jouable, courte, en une ligne. Le dictionnaire actuel n'a que des fiches étymologiques longues : il faut une nouvelle colonne ou un nouveau fichier, avec son import (voir `tool/importer_definitions.dart`).
- [ ] **Le règlement.** Dans `Niveau`, un prix d'origine (ou la règle « prix du 2e indice »), et dans `PartieController` une méthode `demanderOrigine()` : choix de l'anagramme dévoilée, calcul du coût, message.
- [ ] **L'écran.** Un bouton « Origine » à côté de « Indice » dès le niveau 5, avec son prix. La phrase s'affiche sous les cases d'anagrammes.
- [ ] **Le temps.** Lire une origine ne coûte jamais de temps : le chrono se met en pause pendant la lecture, comme pour un mot trouvé (voir `chronoEnPause`).
- [ ] **Les tests, la feuille « Règles et points » et `docs/05-gameplay.md`.**

**À décider avant de coder :**

- L'indice d'origine compte-t-il dans le quota d'indices du mot (`indicesMax`) ou s'y ajoute-t-il ?
- Quelle anagramme dévoile-t-il quand il en reste plusieurs : la première non trouvée, ou le joueur choisit ?
- Que fait-on d'une anagramme sans phrase d'origine : indice masqué, ou refusé sans payer ?
- Qui écrit les phrases (le partenaire, une IA relue) et dans quel format ? Même règle que pour les étymologies : en cas de doute, ne rien inventer.

### 2. Importer les étymologies de `mots-remplis.json`

**Source :** le fichier rendu par le partenaire (613 mots, de C1 à C5).

- [ ] Choisir le format : garder la structure en étapes (une étymologie de ~38 paragraphes) ou l'aplatir en une ligne pour le CSV actuel (`docs/tasks/mots-sans-definition.csv`, 141 245 mots à remplir).
- [ ] Écrire le convertisseur vers `assets/donnees/definitions.json`.
- [ ] Si les étapes sont gardées : adapter l'écran de révélation (`lib/widgets/revelation.dart`) pour les afficher.

### 3. Le mode Serein

**Source :** fiche « Balamo, score et niveaux », section « Le temps ».

- [ ] Réglage pour désactiver la jauge de pari et le chrono, ou multiplier leur durée (×1,5 à ×10).
- [ ] Les manches comptent pour les étoiles comme en mode normal, sans bonus de vitesse.
- [ ] Un classement séparé du classement normal.

### 4. Le tri alphabétique du chevalet

**Source :** fiche « Balamo, score et niveaux », tableau des niveaux.

- [ ] Réservé au niveau 10 : un bouton pour trier les jetons par ordre alphabétique.

### 5. Petits ajustements

- [ ] Renommer le niveau 5 « Choisir son indice » (au lieu de « L'indice se paie ») une fois l'indice d'origine livré.
- [ ] Relancer `dart run tool/importer_mastergrid.dart` : le niveau 8 accepte maintenant jusqu'à 3 anagrammes, ce qui peut ajouter des mots.

## Fait

- [x] Barème, pari à échelle, Coup sûr, prix d'indices croissants, étoiles (fiche « Balamo, score et niveaux »).
- [x] Délai du pari, bonus de vitesse, pause du chrono pendant la lecture d'un mot.
- [x] Documentation du gameplay : [05 · Gameplay](05-gameplay.md).
