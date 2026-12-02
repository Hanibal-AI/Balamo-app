# Balamo, score et niveaux

Nov 30, 2026 · @Micky Willys

## La formule

**Le score d'une manche est la somme du score de ses 5 mots. Chaque mot rapporte ses points de pari et de recherche multipliés par le coefficient du niveau, moins ses indices sans jamais descendre sous zéro, plus un bonus de vitesse sur les niveaux à chrono.**

Vocabulaire retenu : une **manche** = 5 mots ; un **niveau** se franchit en réussissant une manche au seuil.

```latex
\text{Mot} = \max\big(0,\; M \times (P \times J + 15\,a + 10\,G) - I\big) + T
```

```latex
\text{Manche} = \sum_{5\ \text{mots}} \text{Mot}
```

| Variable | Ce qu'elle vaut | Où elle se règle |
| --- | --- | --- |
| M | Coefficient du niveau : 1, 2, 3, 4 ou 5 | Fiche des niveaux |
| P | Points du pari, de 0 à 50 | Le pari |
| J | 2 si le jeton Coup sûr est posé sur ce pari et qu'il est juste, sinon 1 (niveaux 7 à 10, un jeton par manche) | Le pari |
| a | Nombre d'anagrammes trouvées, 15 points chacune | – |
| G | 1 si toutes les anagrammes sont trouvées (+10), sinon 0 | – |
| I | Somme des prix des indices achetés sur ce mot, déjà en points finaux | Les indices |
| T | Bonus de vitesse : 15 % ou 30 % du gain net du mot, niveaux à chrono seulement | Le temps |

Quatre règles d'équité découlent de la formule :

- **Un mot ne descend jamais sous zéro.** Un indice se paie sur le gain du mot en cours, jamais sur les points des mots déjà joués : la règle « on ne retire jamais un point gagné » est tenue.
- **Un mauvais pari ne coupe pas la recherche.** Il rapporte 0 au pari ; les anagrammes trouvées comptent normalement.
- **Le temps ne pénalise jamais.** Il arrête la recherche et peut ajouter un bonus, rien d'autre.
- **Le seuil et les étoiles se calculent sans le bonus de vitesse.** Un joueur lent mais juste progresse ; le bonus sert au classement.

## Le pari

**Le gain du pari est réglé palier par palier pour qu'un joueur qui devine gagne autant avec « oui » qu'avec « non » : seul celui qui sait lire les lettres prend l'avantage.**

Règle de calcul : gain du « non » = gain moyen d'un bon « oui » × (part de mots à anagrammes ÷ part de pièges).

|  | Niveaux 1 à 3 | Niveaux 4 à 7 | Niveaux 8 à 10 |
| --- | --- | --- | --- |
| Forme du pari | Oui / Non | Échelle 0 · 1 · 2 · 3+ | Échelle 0 · 1 · 2 · 3+ |
| Chance qu'un mot soit un piège | 0 % au niveau 1, 25 % ensuite | 25 % | 37,5 % |
| Bon « non » (ou 0) | +30 | +50 | +30 |
| Bon nombre exact | – | +30 | +30 |
| Existence juste, mauvais nombre (ou bon « oui ») | +10 | +10 | +10 |
| Pari faux ou non joué | 0 | 0 | 0 |
| Gain moyen à l'aveugle, « oui » / « non » | 7,5 / 7,5 | 12,5 / 12,5 | 10,4 / 11,3 |

Les pièges sont tirés mot par mot, sans quota : le joueur ne peut pas les compter. Le jeu annonce seulement la fourchette (« 0 à 2 pièges », puis « 1 à 3 »). Au niveau 1, il annonce qu'il n'y en a aucun : le pari s'apprend sans risque. Aux niveaux 8 à 10, le « non » garde moins d'un point d'avance à l'aveugle, parce que les pièges y sont les plus difficiles à repérer.

**Le temps du pari.** Aux niveaux 1 et 2, le joueur parie quand il veut. À partir du niveau 3, il a 10 secondes pour observer et parier (8 secondes aux niveaux 9 et 10) : assez pour sentir les lettres, trop peu pour résoudre de tête. Passé ce délai, le pari compte comme non joué (0 point) et la recherche commence.

**Le jeton Coup sûr** (niveaux 7 à 10) : un par manche, posé sur un pari avant de le valider. Pari juste : ses points doublent. Pari faux : le jeton est perdu, aucun point ne l'est.

## Les indices

**Le prix d'un indice est une fraction de ce que rapporte une anagramme (15 × M), et cette fraction monte palier par palier : presque gratuit pour apprendre, aussi cher qu'une anagramme pour les experts.**

Deux sortes d'indices :

- **Lettre** (tous niveaux) : place la lettre suivante d'une anagramme non trouvée, à sa bonne position.
- **Origine** (à partir du niveau 5) : affiche en une phrase d'où vient l'anagramme cachée (« vient du lin » pour LINGE dans LIGNE). Elle coûte le prix d'un deuxième indice.

Sur un même mot, chaque indice coûte plus que le précédent, pour qu'on ne les achète pas machinalement.

| Niveaux | Indices par mot | Prix 1er / 2e / 3e (points finaux) | En part d'une anagramme | Indice d'origine | Valeur de la dernière anagramme (25 × M) |
| --- | --- | --- | --- | --- | --- |
| 1 à 3 | Toutes les lettres sauf une | 5 / 5 / 5 | 1/3 | – | 25 |
| 4 | 3 | 10 / 15 / 20 | 1/3, 1/2, 2/3 | – | 50 |
| 5 et 6 | 3 | 20 / 30 / 40 | 2/3, 1, 4/3 | 30 | 50 |
| 7 | 2 | 45 / 65 | 1, 1,44 | 65 | 75 |
| 8 et 9 | 2 | 60 / 85 | 1, 1,44 | 85 | 100 |
| 10 | 1 | 100 | 1,33 | 100 | 125 |

Pourquoi ces prix sont équitables :

- **Le pari est réglé avant la recherche.** Un indice ne peut donc pas « sauver » un pari ; il n'achète que des anagrammes.
- **Aucun indice ne coûte plus que la dernière anagramme d'un mot**, qui rapporte 15 points plus le bonus « toutes trouvées » (25 × M). Un indice reste toujours un pari raisonnable pour finir un mot.
- **À partir du niveau 5, le 2e et le 3e indice coûtent autant ou plus qu'une anagramme ordinaire.** Ils ne valent le coup que pour terminer un mot : c'est le sens de « l'indice se paie ».

## Le temps

**Le chrono est compté mot par mot, ne retire jamais de points, et la vitesse rapporte un bonus proportionnel au gain du mot : jusqu'à +30 %, au même poids à tous les niveaux.**

Chrono par mot sur les niveaux 3, 6, 9 et 10 (90, 90, 75 et 60 secondes). Il démarre après le pari et s'arrête pendant la découverte du mot : lire une origine ne coûte jamais de temps. À zéro, la recherche s'arrête : les anagrammes trouvées comptent, le +10 « toutes trouvées » est manqué, rien n'est retiré.

| Mot terminé (toutes les anagrammes trouvées) | Bonus T |
| --- | --- |
| Dans le premier tiers du chrono (« Éclair ») | +30 % du gain net du mot |
| Dans les deux premiers tiers (« Rapide ») | +15 % |
| Plus tard, ou mot non terminé | 0 |
| Bon « non » sur un piège | +30 % (décidé dans la fenêtre de pari) |

Le gain net est le gain du mot après déduction des indices : un mot fini vite grâce aux indices rapporte un bonus plus petit.

**Pourquoi pas un bonus fixe par seconde restante.** La simulation (section des calculs) le montre : avec +1 point par seconde, le bonus d'un joueur expert vaut 103 % du score maximal au niveau 3, mais 10 % au niveau 9. La vitesse écraserait le jeu sur les mots au début et ne compterait presque plus à la fin. Le bonus proportionnel pèse +18 à +21 % chez l'expert, et +7 à +10 % chez un joueur régulier, à tous les niveaux à chrono.

**Pourquoi pas un chrono de manche.** Il pénaliserait la lecture des origines, qui est le cœur de Balamo, et il avantagerait les manches riches en pièges, qui se jouent plus vite.

**Le mode Serein.** Le joueur peut désactiver la jauge de pari et le chrono, ou multiplier leur durée (×1,5 à ×10). Ses manches comptent pour les étoiles exactement comme en mode normal, puisque le seuil se calcule déjà sans bonus de vitesse. Elles ne donnent aucun bonus de vitesse et vont dans un classement séparé (section Accessibilité).

## Les 10 niveaux

**Chaque niveau introduit une seule nouveauté ; le coefficient passe à ×4 dès le niveau 8, ce qui supprime le creux de score entre les niveaux 7 et 8.**

| Niveau | Nouveauté | Mots | Anagrammes par mot | Pièges | Pari | Temps pour parier | Chrono de recherche | M | Indices par mot (prix) | Coup sûr | Seuil |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| **1** Premiers pas | Former un mot | 3-5 lettres, C1 | 1 | Aucun (annoncé) | Oui / Non | Libre | – | ×1 | Lettres − 1 (5) | – | 50 % |
| **2** Premiers pièges | Le doute | 3-5, C1-C2 | 1-2 | 25 % par mot | Oui / Non | Libre | – | ×1 | Lettres − 1 (5) | – | 50 % |
| **3** Championship I | Le temps | 3-5, C1-C2 | 1-2 | 25 % | Oui / Non | 10 s | 90 s | ×1 | Lettres − 1 (5) | – | 50 % |
| **4** Combien ? | L'échelle 0·1·2·3+ | 5-6, C1-C2 | 1-3 | 25 % | Échelle | 10 s | – | ×2 | 3 (10, 15, 20) | – | 50 % |
| **5** Choisir son indice | L'indice d'origine | 5-7, C1-C3 | 1-3 | 25 % | Échelle | 10 s | – | ×2 | 3 (20, 30, 40) | – | 50 % |
| **6** Championship II | Le classement | 5-7, C2-C3 | 1-3 | 25 % | Échelle | 10 s | 90 s | ×2 | 3 (20, 30, 40) | – | 50 % |
| **7** Grand format | Le Coup sûr | 5-8, C3-C4 | 1-3 | 25 % | Échelle | 10 s | – | ×3 | 2 (45, 65) | 1 par manche | 50 % |
| **8** Très grand format | Plus de pièges | 5-10, C3-C4 | 1-3 | 37,5 % | Échelle | 10 s | – | ×4 | 2 (60, 85) | 1 | 50 % |
| **9** Championship III | Le temps se resserre | 5-10, C4-C5 | 1-3 | 37,5 % | Échelle | 8 s | 75 s | ×4 | 2 (60, 85) | 1 | 60 % |
| **10** Battle royale | Tout, et le tri alphabétique | 8-11, C4-C5 | 1-3 | 37,5 % | Échelle | 8 s | 60 s | ×5 | 1 (100) | 1 | 60 % |

Les multiplicateurs ×1, ×2, ×3, ×4, ×5 marquent les paliers. Les voyelles et les consonnes se distinguent par la couleur des jetons à tous les niveaux (voir UX/UI) ; le tri alphabétique, qui avantage les joueurs entraînés au Scrabble, n'est offert qu'au niveau 10. Le seuil se calcule sur le score maximal du tirage réel de la manche, sans indice et sans bonus de vitesse.

## Les calculs

**Avec ce barème, la difficulté monte régulièrement : un joueur régulier franchit les niveaux 1 à 8 en une ou deux manches, puis il lui en faut deux en moyenne aux niveaux 9 et 10 ; un expert passe presque toujours du premier coup.**

Le score maximal varie selon le tirage (nombre de pièges et d'anagrammes) ; le jeu calcule le seuil et les étoiles sur le tirage réel. Les valeurs ci-dessous sont les moyennes attendues, sans indice et sans bonus de vitesse.

| Niveau | Score maximal moyen | Seuil (1 étoile) | 2 étoiles (75 %) | 3 étoiles (90 %) |
| --- | --- | --- | --- | --- |
| 1 | 175 | 88 | 131 | 158 |
| 2 et 3 | 197 | 98 | 148 | 177 |
| 4 à 6 | 650 | 325 | 488 | 585 |
| 7 | 975 | 488 | 731 | 878 |
| 8 | 1 100 | 550 | 825 | 990 |
| 9 | 1 100 | 660 | 825 | 990 |
| 10 | 1 375 | 825 | 1 031 | 1 238 |

&#91;embedded content: Simulation Python, 20 000 manches par niveau et par profil, barème de ce document\]

Les trois profils simulés, dont l'aisance baisse quand les mots se durcissent :

- **Débutant** : pari juste 65 % des fois au niveau 1, 50 % au niveau 10 ; trouve 70 % puis 30 % des anagrammes ; utilise 90 % du chrono.
- **Régulier** : pari juste 80 % puis 65 % ; trouve 90 % puis 55 % des anagrammes ; utilise 60 % du chrono.
- **Expert** : pari juste 92 % puis 85 % ; trouve 98 % puis 85 % des anagrammes ; utilise 35 % du chrono.

Ces profils sont des hypothèses, pas des mesures : les premiers tests remplaceront ces taux par ceux de vrais joueurs, et le même calcul dira s'il faut déplacer un seuil. Le bonus de vitesse ajoute en moyenne +18 à +21 % au score d'un expert et +7 à +10 % à celui d'un régulier sur les niveaux à chrono, sans compter pour le seuil.

## Deux manches calculées pas à pas

**Au niveau 4, le joueur marque 440 points sur 600 possibles et franchit le niveau ; au niveau 10, il marque 1 186 points, dont 1 025 comptent pour le seuil, et décroche deux étoiles.**

**Niveau 4** (×2, pas de chrono, pièges à 25 %, « non » à +50)

| Mot | Pari | Recherche | Calcul | Points |
| --- | --- | --- | --- | --- |
| RÉVEIL (levier, lièvre, livrée) | « 3 », exact : +30 | 3 sur 3 | (30 + 3 × 15 + 10) × 2 | 170 |
| MERCI (crime) | « 2 », mauvais nombre : +10 | 1 sur 1, avec 1 indice à 10 | (10 + 15 + 10) × 2 − 10 | 60 |
| COMPLOT (piège) | « 0 », juste : +50 | – | 50 × 2 | 100 |
| POULE (loupe) | « 0 », faux : 0 | 1 sur 1 : la recherche continue | (0 + 15 + 10) × 2 | 50 |
| ENFER (frêne) | « 1 », exact : +30 | 0 sur 1 | 30 × 2 | 60 |
| **Manche** |  |  |  | **440** |

Score maximal de ce tirage : 170 + 110 + 100 + 110 + 110 = 600. Seuil (50 %) : 300, atteint. Deux étoiles (75 %) : 450, manquées de 10 points.

**Niveau 10** (×5, chrono 60 s, pièges à 37,5 %, « non » à +30, 1 indice à 100, Coup sûr)

| Mot | Pari | Recherche | Calcul | Points |
| --- | --- | --- | --- | --- |
| RAISONNABLE (3 anagrammes) | « 3 », exact, avec Coup sûr : 30 × 2 | 2 sur 3, chrono à zéro | (60 + 2 × 15) × 5 | 450 |
| DESTRUCTION (discuteront, déconstruit) | « 2 », exact : +30 | 2 sur 2 en 15 s : Éclair | (30 + 30 + 10) × 5 = 350, + 30 % | 455 |
| BANDONÉON (piège) | « 0 », juste : +30 | – | 30 × 5 = 150, + 30 % | 195 |
| PATRIOTISME (temporisait) | « 2 », mauvais nombre : +10 | 1 sur 1 en 35 s avec 1 indice : Rapide | (10 + 15 + 10) × 5 − 100 = 75, + 15 % | 86 |
| HOLOGRAPHIE (piège) | « 1 », faux : 0 | – | 0 | 0 |
| **Manche** |  |  |  | **1 186** |

Pour le seuil, on retire le bonus de vitesse : 450 + 350 + 150 + 75 + 0 = 1 025. Score maximal de ce tirage, sans indice, sans Coup sûr ni bonus : 425 + 350 + 150 + 275 + 150 = 1 350. Seuil (60 %) : 810, atteint. Deux étoiles (75 %) : 1 013, atteintes. Trois étoiles (90 %) : 1 215, manquées.

Le Coup sûr peut faire dépasser à un mot son score maximal (450 contre 425 pour RAISONNABLE) : c'est la récompense d'un pari audacieux et juste.

## Game design

**Balamo récompense dans l'ordre le flair (le pari), l'habileté (la recherche) et la curiosité (la découverte). Toutes les règles de score servent ces trois moments, sans jamais punir.**

Trois piliers, qui tranchent les cas non prévus :

1. **Parier avant de chercher.** Le pari se décide sur une lecture rapide des lettres, jamais sur la solution. Tout ce qui révèle le nombre d'anagrammes (les cases du plateau, les pastilles) n'apparaît qu'après le pari.
2. **Ne jamais punir.** Une erreur rapporte zéro, rien de moins. Le temps arrête la recherche, il ne retire rien. La jauge de score ne recule jamais.
3. **Apprendre en jouant.** La découverte du mot est la récompense, pas une pause : elle se joue hors chrono, et l'indice d'origine fait apprendre en cherchant.

Quatre boucles, de la plus courte à la plus longue :

| Boucle | Durée | Ce que le joueur fait | Ce qu'il gagne |
| --- | --- | --- | --- |
| Le mot | 30 à 60 s | Observer, parier, chercher, découvrir | Des points, une carte d'origine |
| La manche | 3 à 6 min | 5 mots | Un score, de 1 à 3 étoiles |
| Le niveau | Quelques manches | Maîtriser une seule nouveauté | Le niveau suivant |
| Le long terme | Jours, semaines | Défi du jour, Grimoire, Championnat | Une série, une collection de racines, un classement ([proposition de gameplay](https://claude.ai/artifact/N7rJ3qJoubYLDaHVZfPAJB)) |

**L'effet des couleurs voyelles / consonnes sur le pari.** Les jetons portent en permanence un double codage voyelle / consonne (bandeau de couleur, forme du jeton, point sous les voyelles) ; **Y compte comme une voyelle**. Les couleurs ne disent pas si une anagramme existe : le barème réglé « à l'aveugle » reste juste. Elles rendent la lecture plus rapide, donc le flair plus payant : c'est voulu. À surveiller en test : si les pièges deviennent trop faciles à repérer (la part de « non » justes monte fortement), on augmente la part de pièges du palier plutôt que de retirer les couleurs. Le bouton de tri voyelles / consonnes disparaît ; le tri alphabétique reste l'outil du niveau 10.

## UX/UI

**L'écran montre les règles au lieu de les expliquer : le joueur ne voit que des gains déjà calculés, des objets qu'il touche et une jauge qui ne recule jamais. Écran de référence : 360 × 800 dp, portrait, à une main ; le toucher est le geste principal, le glisser une option.**

### Les jetons

- **Bois en relief, sans chiffres** : c'est la référence. Le galet plat et uni est la variante du test A/B (section des tests). Une lettre capitale par jeton, sans accent ni valeur de lettre.
- **Les accents** : les jetons n'en ont pas, le mot source les garde (MÛRE), et le rail les fait réapparaître quand une anagramme est validée (MURE devient MURÉ). Au premier mot du niveau 1, une seule ligne d'aide : « É = E ».
- **Polices** : Atkinson Hyperlegible Next Bold sur les jetons (capitale de 28 dp) et dans l'interface ; Lexend Deca pour les cartes et les fiches (18 sp, interligne 1,5, jamais d'italique). Une option « police dyslexie » (Lexend Exa, OpenDyslexic) est proposée comme une préférence, sans promesse d'efficacité.
- **Au toucher** : le jeton s'élève (1 à 4 dp), puis s'aimante dans sa case.

Chaque état passe par au moins deux canaux, jamais par la couleur seule :

| Information | Couleur | Forme | Repère | Son, vibration, lecteur d'écran |
| --- | --- | --- | --- | --- |
| Voyelle (A E I O U Y) | Bandeau bleu de 4 dp | Jeton en pastille arrondie | Point sous la lettre | Son « bois rond » ; « A, voyelle » |
| Consonne | Bandeau vermillon de 4 dp | Coins arrondis de 8 dp | – | Son « clic sec » |
| Lettre d'indice | Fond hachuré | Double bordure | Cadenas | « R, verrouillée, indice » |
| Rail actif | Cadre de 3 dp | – | Flèche ▶ | Petit tic de vibration |
| Anagramme trouvée | Fond bleu pâle | Rail scellé | ✓ et mot accentué | Vibration de confirmation, son, annonce |
| Tentative invalide | Jamais de rouge seul | Courte secousse (aucune en mode réduit) | ✗ et « Pas dans le dico » | Vibration de refus, son grave |
| Piège | – | – | ⚠ et « Piège ! Aucune anagramme cachée ici » | Son « piège » |

Le bleu et le vermillon viennent de la palette d'Okabe et Ito, choisie pour sa résistance aux daltonismes ; la forme suffit à elle seule en niveaux de gris. **Sur le bois, il faut les foncer** : le vermillon d'origine (#D55E00) n'atteint que 2,55:1 sur un bois clair (#E8CF9C), sous le minimum de 3:1. Teintes retenues : bleu #005A8C (4,87:1) et vermillon #A84A00 (3,8:1). La lettre (#1A1A1A) atteint 11,5:1.

### L'écran du pari

1. **En haut** : pause, niveau et coefficient, « Mot 3/5 », étoiles de la manche (icônes et « 2/3 »).
2. **Au centre** : le mot source avec ses accents. Les jetons sont déjà dans le chevalet, à la place exacte qu'ils garderont pendant la recherche.
3. **Les boutons de pari** (76 × 80 dp, zone du pouce) portent le gain final. Niveau 4 : 0 (+100) · 1 (+60) · 2 (+60) · 3+ (+60). Niveau 10 : +150 sur chaque bouton. Plus discrètement, le gain d'une existence juste avec un mauvais nombre : +20 au niveau 4, +50 au niveau 10.
4. **La jauge de pari** (10 s, puis 8 s) est une barre grise de 6 dp, sans rouge, sans clignotement, sans tic-tac ; les secondes sont masquables. À l'expiration, le jeu enregistre une abstention (0 point) : « Pari passé — place à la recherche ».
5. **Le jeton Coup sûr** (64 dp) se trouve en bas à droite (à gauche en mode gaucher). Un toucher l'arme, un toucher sur un pari l'engage ; le glisser marche aussi. Une fois armé, les boutons affichent le gain doublé (+300 au niveau 10) ; un second toucher sur le jeton le désarme. Consommé, il reste en fantôme grisé jusqu'à la fin de la manche.
6. **Le nombre d'anagrammes reste invisible pendant le pari** : les rails n'apparaissent qu'à la transition.

**La transition vers la recherche (750 ms)** : le pari choisi devient un badge en haut (« Pari : 3+ ×2 »), les boutons de pari cèdent leur place aux outils, puis les rails se déplient sous le mot. Le chevalet ne bouge pas. En mode « animations réduites », un seul fondu de 150 ms.

### Le plateau de recherche

- **Le chevalet** est placé au tiers central-bas de l'écran, jamais dans les coins, où le toucher est le moins précis. Jetons de 48 × 56 dp espacés de 8 dp, avec une zone tactile de 56 × 68 dp (environ 10,5 × 12,7 mm). Une rangée jusqu'à 6 lettres, deux à partir de 7 : 6 + 5 pour 11 lettres, soit 6 × 48 + 5 × 8 = 328 dp, la largeur utile de 360 dp moins deux marges de 16 dp. Les positions ne changent pas pendant tout le mot. Option « Jetons XL » : 72 dp sur trois rangées (4 + 4 + 3).
- **Les rails** : une rangée de cases par anagramme, avec des cases de 28 × 40 dp. Le rail entier (328 × 44 dp) se touche pour l'activer ; un seul est actif à la fois. Les lettres se posent toujours de gauche à droite.
- **La validation** : quand le rail est plein, la vérification part au bout de 600 ms, annulable par ⌫ ; une option de validation manuelle ajoute un bouton « Valider ». Mot valide : le rail se scelle, les accents réapparaissent, le chevalet se recompose pour l'anagramme suivante. Mot inconnu : ✗ « Pas dans le dico », et les lettres reviennent au chevalet.
- **Les indices** sont sur une rangée à part, sous les actions, pour éviter les achats accidentels ; le coût est écrit sur le bouton (« Lettre −20 », « Origine −30 »). La lettre d'indice se verrouille dans le rail actif, à sa position, et laisse un fantôme en pointillés dans le chevalet ; ce rail attend alors cette anagramme. L'indice d'origine se confirme par un second toucher dans les 3 secondes (« Confirmer −30 »).
- **Le chrono** est une barre grise de 6 dp qui se vide de droite à gauche. Deux encoches marquent les seuils Éclair (⚡) et Rapide (➜) et s'éteignent sans alerte au passage. Les secondes sont masquables et un bouton pause de 48 dp reste toujours visible. Le chrono se met en pause quand l'application passe en arrière-plan, et pendant la découverte.

| Geste | Effet |
| --- | --- |
| Toucher un jeton du chevalet | Le pose dans la prochaine case vide du rail actif |
| Toucher une lettre posée | La renvoie à sa place dans le chevalet |
| ⌫ Retirer | Retire la dernière lettre posée |
| Vider le rail | Renvoie toutes les lettres non verrouillées |
| Toucher un rail | L'active |
| Mélanger | Remélange le chevalet |
| Appui long de 400 ms, puis glisser (option) | Réordonne le chevalet ou vise une case précise |
| A→Z (niveau 10) | Trie le chevalet par ordre alphabétique |

### La découverte

Une carte courte par mot trouvé (15 mots au plus, Lexend 20 sp) : le mot, « forme de doper » s'il s'agit d'une forme conjuguée, la définition et l'origine en une phrase. Elle reste affichée jusqu'au toucher sur « Mot suivant » (56 dp, zone du pouce) ; une avance automatique de 4,5 à 10 secondes est en option. « Le voyage du mot » s'ouvre d'un toucher, et le Grimoire s'enrichit en même temps.

### La fin de manche

- **La jauge de manche** porte trois repères : seuil, 75 %, 90 %. Elle avance à la clôture de chaque mot, jamais pendant la recherche : un indice acheté ne la fait jamais reculer.
- **Le bonus de vitesse** s'affiche à part (« +105 vitesse ») : il compte pour le classement, pas pour les étoiles.
- **Le récapitulatif** reprend les 5 mots (pari juste ou faux, anagrammes trouvées, points). Chaque mot rouvre sa carte.

### Apprendre sans fenêtre d'explication

Chaque nouveauté se découvre par un signe à l'écran, jamais par une fenêtre de texte.

| Niveau | Nouveauté | Ce que l'écran montre |
| --- | --- | --- |
| 1 | Le pari, le toucher, les accents | Une main fantôme animée une seule fois ; accents révélés au premier mot trouvé ; « É = E » |
| 2 | Les pièges, le plancher à zéro | Premier pari faux : le compteur rebondit sur un socle « 0 » marqué d'un bouclier, et la recherche continue. Premier piège : ⚠ « Piège ! Aucune anagramme cachée ici » |
| 3 | Le temps | Jauge de pari et chrono, avec l'étiquette « Bonus si rapide » ; légende « ⚡ ne compte pas pour les étoiles » |
| 4 | L'échelle 0 · 1 · 2 · 3+ | Quatre boutons avec leurs gains ; au premier pari, les rails se déplient face à lui (« 2 anagrammes ») |
| 5 | L'indice d'origine | Le bouton apparaît avec un halo de 2 secondes, son coût écrit dessus |
| 6 | Le classement | Le Championnat de la semaine en fin de manche |
| 7 | Le Coup sûr | Le jeton apparaît dans la zone du pouce : « Double si juste. Sans risque. » |
| 8 | Plus de pièges | « 1 à 3 pièges » annoncé en début de manche |
| 9 | Le temps se resserre | Jauge de pari de 8 secondes, chrono de 75 secondes |
| 10 | 8 à 11 lettres, tri alphabétique | Le bouton A→Z rejoint les outils |

### Vibrations et sons

Une seule vibration par action, aucune vibration continue, au plus trois sons par seconde, et toujours un signal visuel en plus. Les vibrations passent par les constantes Android prédéfinies (`performHapticFeedback`), qui respectent le réglage du téléphone ; aucune vibration brute.

| Événement | Constante Android |
| --- | --- |
| Toucher un jeton | `KEYBOARD_TAP` |
| Changer de rail ou de cran de pari | `SEGMENT_TICK` (Android 14, repli automatique) |
| Début de glisser | `DRAG_START` (Android 14, repli automatique) |
| Dépôt dans une case | `GESTURE_END` |
| Anagramme validée, Coup sûr engagé | `CONFIRM` |
| Tentative invalide, lettre verrouillée | `REJECT` |
| Passage des seuils du chrono | Aucune |

Quatre signatures sonores de 200 ms au plus, distinctes par le timbre et pas seulement par la hauteur : voyelle (bois rond), consonne (clic sec), anagramme validée (trois notes montantes), piège (deux notes descendantes). Chaque son a son sous-titre en option (« ♪ Piège »).

## Accessibilité

**Balamo vise le niveau AA des règles WCAG 2.2, et le niveau AAA là où le jeu le demande : lettres à 7:1 de contraste, cibles de 48 dp, jeu sans limite de temps avec son propre classement.** Les règles s'appuient sur quatre référentiels : WCAG 2.2 (W3C), Material Design et la documentation Android, les Game Accessibility Guidelines (GAG) et les Xbox Accessibility Guidelines (XAG).

| Exigence | Règle dans Balamo | Référence |
| --- | --- | --- |
| Taille des cibles | Jetons, boutons et outils : 48 dp minimum, espacés de 8 dp ; zone tactile des jetons de 56 × 68 dp. Les cases de rail (28 dp) dépassent le minimum de 24 dp, et toute action sur une case a un équivalent plus grand (⌫, Vider le rail). | [WCAG 2.5.8](https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum) (AA) ; 2.5.5 (AAA) ; Material (48 × 48 dp) |
| Pas de glisser ni de geste de trajectoire obligatoire | Tout se joue au toucher. Un toucher se valide au relâchement ; si le doigt sort de la cible avant, rien ne se passe. Option « anti-doublon » : un second toucher sur la même cible en moins de 300 ms (ou 500 ms) est ignoré. Mode « Toucher uniquement » : le glisser est désactivé. | [WCAG 2.5.7](https://w3.org/WAI/standards-guidelines/wcag/new-in-22/) (AA) ; 2.5.1 ; GAG |
| Contraste | Lettres des jetons : 11,5:1 sur le bois clair. Textes : 4,5:1 minimum. Bandeaux, cadres, chrono et autres éléments graphiques : 3:1 minimum. Mode contraste élevé : 7:1 partout. | [WCAG 1.4.3](https://w3.org/WAI/WCAG21/Understanding/contrast-minimum.html) (AA), 1.4.6 (AAA), 1.4.11 ; XAG 102 |
| La couleur jamais seule | Voyelle ou consonne : forme et point en plus du bandeau. États du jeu : icône et texte en plus de la couleur. | [WCAG 1.4.1](https://www.disabilityworld.org/toolkit/standards/wcag/) (A) ; GAG |
| Temps ajustable | **Mode Serein** : jauge de pari et chrono désactivés. **Temps ajusté** : ×1,5, ×2, ×3 ou ×10. Les manches comptent pour les étoiles comme en mode normal, sans bonus de vitesse, et vont dans un classement « Serein » séparé, avec un badge « temps ajusté ». Le classement « Chrono » est réservé au temps par défaut. | [WCAG 2.2.1](https://www.disabilityworld.org/toolkit/standards/wcag/) (A) : désactiver, ou ajuster jusqu'à 10 fois la durée |
| Lire à son rythme | Les cartes de découverte restent affichées jusqu'au toucher. | GAG |
| Animations | Réglage système « Supprimer les animations » respecté, plus trois niveaux dans le jeu : complètes, réduites (fondus de 150 ms au plus), aucune. | [WCAG 2.3.3](https://www.disabilityworld.org/toolkit/standards/wcag/) (AAA) |
| Taille du texte | Texte de lecture en sp, testé à 200 % ; jetons en dp, compensés par le mode Jetons XL. | [WCAG 1.4.4](https://www.disabilityworld.org/toolkit/standards/wcag/) (AA) ; Android 14 |

**Le chrono ne relève d'aucune exception de la règle 2.2.1.** Il ne s'agit pas d'un événement en temps réel partagé par tous les joueurs (comme un tournoi simultané), donc l'exception « temps réel » ne s'applique pas. D'où le mode Serein, sur le modèle de SpellTower, où chaque mode a son propre classement.

**Lecteur d'écran (TalkBack).** Chaque jeton s'annonce avec sa lettre, sa nature et sa place (« R, consonne, position 3 sur 11 », puis « verrouillée » s'il y a lieu). Un double toucher pose la lettre dans le rail actif. Des actions supplémentaires sont proposées : « Poser dans le rail 2 », « Déplacer à gauche », « Déplacer à droite ». Chaque rail s'annonce (« Anagramme 2 sur 3, 4 lettres posées sur 11 »), et les validations sont lues sans interrompre le joueur. Le chrono n'est annoncé qu'à la demande.

**Une main.** Le chevalet, les actions et le Coup sûr sont dans la zone du pouce, sans aucune cible dans les coins. Le mode gaucher inverse la barre d'action et la place du Coup sûr. Le mot source reste visible en haut.

### L'écran « Confort et accessibilité »

Il est proposé au premier lancement, avant le niveau 1, puis accessible depuis le menu pause. Chaque canal se règle séparément : beaucoup de joueurs demandent des réglages fins plutôt qu'un simple tout ou rien.

| Rubrique | Réglages (valeur par défaut en premier) |
| --- | --- |
| Vision | Contraste élevé : non / oui. Thème : système / clair / sombre. Jetons : standard / XL. Texte des cartes : 18 sp (de 16 à 28). Police de lecture : Lexend Deca / Lexend Exa / Atkinson / OpenDyslexic. Couleurs voyelles et consonnes : bleu-vermillon / monochrome (forme seule). |
| Mouvement | Animations : réglage du système / complètes / réduites / aucune. Confettis : oui / non. |
| Motricité | Manipulation : toucher et glisser / toucher uniquement. Main : droitier / gaucher. Anti-doublon : non / 300 ms / 500 ms. Validation : automatique / manuelle. |
| Temps | Chrono : standard / ×1,5 / ×2 / ×3 / ×10 / désactivé (Serein). Afficher les secondes : oui / non. Cartes : au toucher / avance automatique de 4,5 à 10 s. |
| Son et vibrations | Volumes séparés : effets 70 %, musique 40 %, voix 80 %. Sons voyelle et consonne : oui / non. Sous-titres des sons : non (oui si TalkBack est actif). Vibrations : système / renforcées / aucune. |
| Compréhension | Bouton « ? » permanent qui rappelle les règles du niveau. Gains affichés : simples (+50) / détaillés (10 × 5). |
| Lecteur d'écran | Annonces courtes / longues. |

### Ce qui entre dans la première version

| Première version | Version suivante |
| --- | --- |
| Toucher pour placer, retour par toucher, ⌫ et Vider le rail | TalkBack complet (actions supplémentaires, annonces des validations) ; en première version, les libellés et le toucher seuls |
| Chevalet à 48 dp sur 6 + 5 jetons, zones tactiles de 56 × 68 dp | Glisser pour réordonner le chevalet |
| Double codage voyelle et consonne | Police OpenDyslexic, couleurs personnalisables |
| Atkinson Hyperlegible Next et Lexend | Signatures sonores affinées, clavier physique et contacteurs |
| Mode Serein et classement séparé, temps ajustable jusqu'à ×10 |  |
| Cartes au toucher, animations réduites, réglage système respecté |  |
| Vibrations Android prédéfinies et interrupteur, volumes séparés, sous-titres des sons |  |
| Mode gaucher, anti-doublon, contraste élevé, Jetons XL |  |

Les durées (600 ms, 400 ms, 300 ms, 750 ms) et les tailles de cases sont des hypothèses à régler en test. Les contrastes sont à mesurer sur les vraies textures de bois avant de figer le design. Les gains de lecture annoncés pour Lexend proviennent surtout de ses créateurs : la police est retenue pour son dessin, pas pour une efficacité prouvée.

## Ce qui reste à valider en test

**Le barème est cohérent sur le papier ; cinq réglages ne se confirment qu'avec de vrais joueurs.**

| Réglage | Ce qui le confirme | Si le test le contredit |
| --- | --- | --- |
| Le saut entre les niveaux 8 et 9 (réussite du joueur régulier : 80 % puis 51 %) | Taux d'abandon au niveau 9 | Seuil du niveau 9 à 55 % au lieu de 60 % |
| L'équilibre du pari | Part de « non » joués par niveau : ni systématique, ni absente | Ajuster le gain du « non » de ±5 points au palier concerné |
| La fenêtre de pari (10 s, puis 8 s) | Part des paris non joués dans le délai | Allonger de 2 secondes |
| Le chrono de 60 s pour 11 lettres au niveau 10 | Part des mots terminés avant zéro | Passer à 75 s |
| Les formes très rares du degré C5 (*rétivetés*, *cramoisîmes*) | Signalements « mot injuste » | Les retirer de la réserve |

Les profils de joueurs de la simulation seront remplacés par les taux mesurés : le même calcul redonnera alors les seuils exacts.

### Tests d'accessibilité et d'interface avant publication

| Test | Comment | Critère de réussite |
| --- | --- | --- |
| Daltonisme | Écrans de pari et de recherche simulés en protanopie, deutéranopie, tritanopie et niveaux de gris | Tous les jetons classés voyelle ou consonne par la forme seule ; lettre verrouillée reconnue sans couleur |
| Contraste | Mesure à l'outil sur chaque couleur, sur les vraies textures de bois | Lettres ≥ 7:1, textes ≥ 4,5:1, éléments graphiques ≥ 3:1, aucune alerte de taille de cible |
| Une main, petit écran | Écrans de 360 × 640 et 360 × 800 dp, pouce droit puis gauche, debout | Un mot de 11 lettres terminé en moins de 120 s sans changer de prise ; moins de 3 % de touchers erronés |
| Transport | 5 mots joués en marchant ou dans un bus | Aucune lettre posée par erreur et laissée ; taux d'erreur au plus 1,5 fois celui du test assis |
| Tremblements | Gant épais ou gant de simulation, anti-doublon à 300 ms | Aucune lettre en double, aucun indice acheté par erreur |
| Lecteur d'écran | Une manche du niveau 4 jouée les yeux fermés | Chaque jeton annoncé avec sa nature, rail actif clair, validation annoncée, aucun glisser nécessaire |
| Texte à 200 % et Jetons XL | Réglages du téléphone au maximum | Aucun texte coupé, aucune cible qui en chevauche une autre |
| Animations coupées | Réglage système, puis option « aucune » | Validation, erreur et transition comprises sans aucun mouvement |
| Lecteurs dyslexiques (5 joueurs au moins) | Comparaison des polices sur les cartes, repérage de I/L/J et O/Q/C/G sur les jetons | Préférences et confusions notées ; repérage au moins aussi rapide qu'avec la police par défaut |
| Seniors (5 joueurs de 65 ans et plus) | Niveaux 1 à 4 sans aide | Plancher à zéro et échelle 0 · 1 · 2 · 3+ reformulés correctement ; anxiété liée au chrono ≤ 2 sur 5 |
| Test A/B des jetons | Bois sans chiffres contre galet plat, 10 mots, 20 joueurs habitués au Scrabble | Le jeton qui donne le moins de tentatives hors règles et le premier toucher le plus rapide devient la référence |
| Équité des classements | Scripts de test côté serveur | Aucun score Serein ou à temps ajusté dans le classement Chrono ; badge visible ; étoiles identiques entre modes pour une même performance |

Ce document remplace le document « Balamo, système de score équitable » sur six points : le gain du « non » réglé par palier (30, 50, 30), l'échelle 0 · 1 · 2 · 3+ dès le niveau 4, les pièges tirés mot par mot au lieu d'un nombre fixe par manche, le plancher à zéro par mot, le coefficient du niveau 8 (×4 au lieu de ×3, avec les indices à 60 et 85 points) et le bonus de vitesse (proportionnel, au lieu de +1 ou +2 points par seconde).
