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

- [x] **L'interrupteur.** `Fonctionnalites.indiceOrigine` (`lib/config/fonctionnalites.dart`), désactivé par défaut ; on l'active avec `--dart-define=INDICE_ORIGINE=true`. Tout le code ci-dessous doit s'y brancher (bouton, prix, `demanderOrigine()`).
- [x] **Le format des données.** Colonne facultative `indice_origine` du CSV et champ facultatif du JSON, importés par `tool/importer_definitions.dart` et `tool/importer_fiches.dart`, lus par `DonneesJeu.indiceOrigine()` (voir [le mode d'emploi](tasks/LISEZMOI.md)).
- [ ] **Les données elles-mêmes.** Écrire une phrase par anagramme jouable (aucune n'est encore fournie), en commençant par les niveaux 5 et 6.
- [ ] **Le règlement.** Dans `Niveau`, un prix d'origine (ou la règle « prix du 2e indice »), et dans `PartieController` une méthode `demanderOrigine()` : choix de l'anagramme dévoilée, calcul du coût, message.
- [ ] **L'écran.** Un bouton « Origine » à côté de « Indice » dès le niveau 5, avec son prix. La phrase s'affiche sous les cases d'anagrammes.
- [ ] **Le temps.** Lire une origine ne coûte jamais de temps : le chrono se met en pause pendant la lecture, comme pour un mot trouvé (voir `chronoEnPause`).
- [ ] **Les tests, la feuille « Règles et points » et `docs/05-gameplay.md`.**

**À décider avant de coder :**

- L'indice d'origine compte-t-il dans le quota d'indices du mot (`indicesMax`) ou s'y ajoute-t-il ?
- Quelle anagramme dévoile-t-il quand il en reste plusieurs : la première non trouvée, ou le joueur choisit ?
- Que fait-on d'une anagramme sans phrase d'origine : indice masqué, ou refusé sans payer ?
- Qui écrit les phrases (le partenaire, une IA relue) ? Le format est prêt ; même règle que pour les étymologies : en cas de doute, ne rien inventer.

### 2. Remplir les 141 000 mots restants

Les 613 premiers mots sont importés (voir « Fait »). Il reste les mots de `docs/tasks/mots-sans-definition.csv` : même chaîne de travail, par lots, en commençant par les C1.

- [x] Exporter le CSV de ce qu'il reste à remplir : `dart run tool/exporter_a_remplir.dart` (voir [le mode d'emploi](tasks/LISEZMOI.md)).
- [ ] Décider si les lots suivants sont rendus au format fiche complète (comme `mots-remplis.json`) ou en une phrase (CSV).
- [ ] Faire compter les mots de `fiches.json` comme remplis dans le rapport de `tool/importer_definitions.dart` (aujourd'hui, les 613 restent listés « sans définition »).
- [ ] Relire les définitions importées : elles portent la mention « définition à relire ».

#### Source possible pour C4 et C5 : le Wiktionnaire français

Sondage du 2 décembre 2026 (échantillons de 50 à 60 mots tirés au hasard par degré, via l'API de fr.wiktionary.org, à confirmer sur un échantillon plus grand) :

| Degré | Page existante | Formes conjuguées ou accordées | Lemmes avec une vraie étymologie |
| --- | --- | --- | --- |
| C1 | 100 % | environ 30 % | environ 70 % des lemmes |
| C4 | 98 % | environ 40 % | environ 54 % des lemmes |
| C5 | 95 % | **environ 90 %** | 2 lemmes sur 4 (trop peu pour conclure) |

- Les formes (C5 surtout) ont presque toutes une définition (« Pluriel de… », « Première personne du… ») : elles peuvent se générer par règle, sans IA.
- Beaucoup de lemmes ont seulement une étymologie « à écrire » (ébauche) : environ 30 % en C1, 45 % en C4. Pour ceux-là, il faudra une autre source ou une rédaction relue.
- Licence du Wiktionnaire : CC BY-SA, il faudra citer la source dans l'app.
- [ ] Mesurer la couverture sur toute la liste avec le dump du Wiktionnaire (et non page par page : l'API limite le débit).
- [ ] Écrire un outil qui produit un CSV au format du mode d'emploi à partir du dump.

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

- [x] Lots 1 et 2 de textes (200 mots C1 courants : définition, étymologie en une phrase, indice d'origine), dans `docs/tasks/definitions-remplies.csv`, à relire.
- [x] Import des 613 fiches de `mots-remplis.json` (`tool/importer_fiches.dart`, `assets/donnees/fiches.json`) : définition, voyage du mot en étapes, « À retenir » et sources.
- [x] Barème, pari à échelle, Coup sûr, prix d'indices croissants, étoiles (fiche « Balamo, score et niveaux »).
- [x] Délai du pari, bonus de vitesse, pause du chrono pendant la lecture d'un mot.
- [x] Documentation du gameplay : [05 · Gameplay](05-gameplay.md).
