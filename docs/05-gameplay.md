# 05 · Gameplay

Comment on joue à Balamo et comment les points sont attribués. Les valeurs viennent de `lib/logic/regles.dart` (barème commun) et `lib/models/niveau.dart` (réglages par niveau) ; la feuille « Règles et points » de l'application lit les mêmes fichiers.

## Le principe

Une **partie** compte **5 mots**. Pour chaque mot, le joueur passe par trois temps :

1. **Le pari** : ce mot a-t-il des anagrammes, et combien ? Les pièges (mots sans anagramme) sont là pour piéger les paris faciles.
2. **La recherche** : il reconstitue les anagrammes avec les jetons. Un indice est possible, contre des points.
3. **La révélation** : sens et étymologie des mots trouvés. Un mot piège révèle sa propre histoire.

Une partie rapporte un score. S'il atteint l'**objectif** du niveau, le niveau suivant se débloque.

## Les deux modes

| Mode | Niveaux | Particularité |
| --- | --- | --- |
| **Entraînement** | 1, 2, 4, 5, 7, 8 | Pas de chrono de recherche. On apprend une règle à la fois. |
| **Compétition** | 3, 6, 9, 10 | Chrono de recherche par mot, bonus de vitesse, temps de recherche affiché au bilan. |

À l'accueil, choisir une catégorie sélectionne son plus haut niveau débloqué. Seul le niveau 1 est ouvert au départ.

## Le score d'un mot

```text
mot = max(0, M × (P × J + 15·a + 10·G) − I) + T
```

| Lettre | Signification |
| --- | --- |
| **M** | Multiplicateur du niveau (×1 à ×5) |
| **P** | Points du pari (voir plus bas) |
| **J** | 2 si le jeton Coup sûr est posé sur un pari juste, sinon 1 |
| **a** | Nombre d'anagrammes trouvées (15 points chacune) |
| **G** | 1 si toutes les anagrammes sont trouvées (+10), sinon 0 |
| **I** | Prix des indices achetés sur ce mot |
| **T** | Bonus de vitesse (niveaux de compétition) |

Le score de la partie est la somme des 5 mots. Quatre règles d'équité :

- **Un mot ne descend jamais sous zéro.** Un indice se paie sur le gain du mot en cours, jamais sur les mots déjà joués.
- **Un mauvais pari ne coupe pas la recherche.** Il rapporte 0, mais les anagrammes trouvées comptent.
- **Le temps ne retire jamais de points.** Il arrête la recherche et peut ajouter un bonus.
- **L'objectif et les étoiles se calculent sans le bonus de vitesse.** Un joueur lent mais juste progresse ; la vitesse sert au classement et au record.

## Le pari

| | Niveaux 1 à 3 | Niveaux 4 à 7 | Niveaux 8 à 10 |
| --- | --- | --- | --- |
| Forme | Oui / Non | Non, ou 1, 2, 3+ | Non, ou 1, 2, 3+ |
| Bon « non » sur un piège | +30 | **+50** | +30 |
| Bon nombre exact | – | +30 | +30 |
| « Oui » juste (ou nombre faux) | +10 | +10 | +10 |
| Pari faux ou non joué | 0 | 0 | 0 |

- Le bon nombre **remplace** le +10 du « oui », il ne s'y ajoute pas. « 3+ » vaut pour trois anagrammes ou plus.
- **Les pièges** sont tirés mot par mot, sans quota : le joueur ne peut pas les compter.

| Niveau | Chance qu'un mot soit un piège |
| --- | --- |
| 1 | 0 % (le pari s'apprend sans risque) |
| 2 à 7 | 25 % |
| 8 à 10 | 37,5 % |

- **Le délai du pari** : libre aux niveaux 1 et 2, **10 s** aux niveaux 3 à 8, **8 s** aux niveaux 9 et 10. Passé ce délai, le pari est non joué (0 point) et la recherche commence.
- **Le jeton Coup sûr** (niveaux 7 à 10) : un par partie, posé avant de valider. Pari juste : ses points doublent. Pari faux : le jeton est perdu, aucun point ne l'est.

## La recherche

Les jetons se touchent (ils partent sur le plateau ou reviennent au chevalet) ou se glissent à la bonne place. Une anagramme utilise toutes les lettres ; les accents sont ignorés ; les formes conjuguées et les pluriels comptent.

- Chaque anagramme trouvée : **+15** (× multiplicateur).
- Toutes trouvées : **+10** de plus.
- « Voir les réponses » arrête la manche et dévoile tout, sans bonus.

## Les indices

Un indice dévoile une lettre de plus de chaque anagramme restante (jamais la dernière lettre). **Chaque indice d'un même mot coûte plus cher que le précédent**, pour qu'on ne les achète pas machinalement. Les prix sont en points finaux (déjà multipliés).

| Niveaux | Indices par mot | Prix 1er / 2e / 3e |
| --- | --- | --- |
| 1 à 3 | toutes les lettres sauf une | 5 |
| 4 | 3 | 10 / 15 / 20 |
| 5 et 6 | 3 | 20 / 30 / 40 |
| 7 | 2 | 45 / 65 |
| 8 et 9 | 2 | 60 / 85 |
| 10 | 1 | 100 |

Le pari est réglé avant la recherche : un indice ne peut donc pas « sauver » un pari, il n'achète que des anagrammes.

## Le temps (compétition)

- **Chrono de recherche, par mot** : 90 s (niveaux 3 et 6), 75 s (niveau 9), 60 s (niveau 10). Il démarre après le pari. À zéro, la recherche s'arrête : les anagrammes trouvées comptent, le +10 « toutes trouvées » est manqué, rien n'est retiré.
- **Pause de lecture** : le chrono s'arrête quand un mot trouvé (ou une origine relue) s'affiche, et repart au premier geste sur le jeu ou au toucher de la pastille. Lire ne coûte jamais de temps, et la pause ne compte pas dans le bonus.
- **Bonus de vitesse T**, sur un mot terminé (toutes les anagrammes trouvées) :

| Mot terminé… | Bonus |
| --- | --- |
| dans le premier tiers du chrono (« Éclair ») | +30 % du gain net du mot |
| dans les deux premiers tiers (« Rapide ») | +15 % |
| plus tard, ou mot non terminé | 0 |
| bon « non » sur un piège | +30 % |

Le gain net est celui du mot après déduction des indices.

## Les 10 niveaux

Les mots viennent du dictionnaire : `C1` (courant) à `C5` (très rare).

| Niveau | Titre | Mode | Mots (lettres, degré) | Anagrammes | Pari | Multiplicateur | Chrono | Coup sûr | Objectif |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Premiers pas | Entraînement | 3-5, C1 | 1 | Oui / Non | ×1 | – | – | 50 % |
| 2 | Premiers pièges | Entraînement | 3-5, C1-C2 | 1-2 | Oui / Non | ×1 | – | – | 50 % |
| 3 | Championship I | Compétition | 3-5, C1-C2 | 1-2 | Oui / Non, 10 s | ×1 | 90 s | – | 50 % |
| 4 | Combien ? | Entraînement | 5-6, C1-C2 | 1-3 | Échelle, 10 s | ×2 | – | – | 50 % |
| 5 | L'indice se paie | Entraînement | 5-7, C1-C3 | 1-3 | Échelle, 10 s | ×2 | – | – | 50 % |
| 6 | Championship II | Compétition | 5-7, C2-C3 | 1-3 | Échelle, 10 s | ×2 | 90 s | – | 50 % |
| 7 | Grand format | Entraînement | 5-8, C3-C4 | 1-3 | Échelle, 10 s | ×3 | – | oui | 50 % |
| 8 | Très grand format | Entraînement | 5-10, C3-C4 | 1-3 | Échelle, 10 s | ×4 | – | oui | 50 % |
| 9 | Championship III | Compétition | 5-10, C4-C5 | 1-3 | Échelle, 8 s | ×4 | 75 s | oui | 60 % |
| 10 | Battle royale extrême | Compétition | 8-11, C4-C5 | 1-3 | Échelle, 8 s | ×5 | 60 s | oui | 60 % |

## Objectif, étoiles et record

- **Score maximal du tirage** : pour chaque mot, le meilleur pari possible + 15 par anagramme + 10, ou le gain du « non » pour un piège, le tout × multiplicateur. Il se calcule sur les 5 mots réellement tirés, sans indice, sans Coup sûr ni bonus de vitesse.
- **Objectif** (1 étoile) : 50 % du score maximal (60 % aux niveaux 9 et 10). L'atteindre débloque le niveau suivant, une seule fois.
- **2 étoiles** : 75 %. **3 étoiles** : 90 %.
- **Record** : meilleur score atteint par niveau, bonus de vitesse compris. Il est mémorisé sur l'appareil.

## Exemple : une manche au niveau 4 (×2)

| Mot | Pari | Recherche | Calcul | Points |
| --- | --- | --- | --- | --- |
| RÉVEIL (3 anagrammes) | « 3 », exact : +30 | 3 sur 3 | (30 + 3 × 15 + 10) × 2 | 170 |
| MERCI (1 anagramme) | « 2 », mauvais nombre : +10 | 1 sur 1, 1 indice à 10 | (10 + 15 + 10) × 2 − 10 | 60 |
| COMPLOT (piège) | « 0 », juste : +50 | – | 50 × 2 | 100 |
| POULE (1 anagramme) | « 0 », faux : 0 | 1 sur 1 | (0 + 15 + 10) × 2 | 50 |
| ENFER (1 anagramme) | « 1 », exact : +30 | 0 sur 1 | 30 × 2 | 60 |
| **Partie** | | | | **440** |

Score maximal de ce tirage : 600. Objectif (50 %) : 300, atteint. Deux étoiles (75 %) : 450, manquées de 10 points.

## Pas encore dans le jeu

- L'indice d'origine (« vient du lin », à partir du niveau 5), voir la [roadmap](roadmap.md).
- Le mode Serein (jauge de pari et chrono désactivables ou allongés, classement séparé).
- Le tri alphabétique du chevalet, réservé au niveau 10.
