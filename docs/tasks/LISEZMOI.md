# Remplir les définitions et étymologies

Fichier : `mots-sans-definition.csv`, séparé par des barres verticales `|`, en UTF-8.

```text
id|mot|categorie|definition|etymologie
```

Une 6e colonne facultative, `indice_origine`, fournit la phrase de l'indice « Origine » (voir plus bas).

## Règles

1. Un mot par ligne, toujours **5 colonnes**, donc exactement 4 barres `|`.
2. Remplir seulement `definition` et `etymologie`. Ne pas modifier `id`, `mot` ni `categorie`.
3. Virgules, points-virgules, apostrophes, guillemets et parenthèses sont libres : aucun guillemet à ajouter autour du texte.
4. Interdits dans le texte : la barre `|` et le retour à la ligne.
5. En cas de doute sur une étymologie, laisser la colonne vide. Ne rien inventer.
6. Forme conjuguée ou accordée : commencer la définition par « Forme de … : ».

## L'indice « Origine » (colonne facultative)

À partir du niveau 5, le joueur peut acheter l'indice **Origine** : une phrase qui dit d'où vient une anagramme cachée, sans la nommer. Pour la fournir, ajouter une 6e colonne `indice_origine` (en-tête complet : `id|mot|categorie|definition|etymologie|indice_origine`). Les fichiers à 5 colonnes restent valides ; dans un fichier à 6 colonnes, toutes les lignes ont 6 colonnes (donc 5 barres `|`).

Règles de la phrase :

1. Une courte phrase, **80 caractères au maximum**, sans `|` ni retour à la ligne.
2. Elle **ne contient pas le mot** qu'elle aide à trouver (l'import la refuse sinon).
3. Elle dit l'origine, pas le sens : « vient du lin » pour LINGE, pas « vêtement ».
4. En cas de doute, laisser vide. Ne rien inventer.

Ligne remplie :

```text
LINGE|linge|C1|Ensemble des tissus et vêtements de la maison.|Du latin « lineus », « de lin ».|vient du lin
```

La phrase est portée par l'orthographe qu'elle décrit : LIGNE et LINGE ont chacun la leur.

## Exemple

Ligne à remplir :

```text
CAVE|cave|C1||
```

Ligne remplie :

```text
CAVE|cave|C1|Pièce située sous le rez-de-chaussée, souvent utilisée pour conserver le vin.|Du latin « cava », « creux, cavité ».
```

## Consigne à donner à une IA

> Complète les colonnes `definition` et `etymologie` des lignes ci-dessous en respectant les règles de ce document. Réponds uniquement avec les lignes complétées, dans le même ordre, dans un bloc de texte brut.

Envoyer les lignes par lots (50 à 100) avec la ligne d'en-tête, puis vérifier que le lot rendu contient le même nombre de lignes et les mêmes `id`.

## La colonne `categorie`

De `C1` (courant) à `C5` (très rare) : c'est le degré de la série dans laquelle le mot est joué. Elle sert à choisir quoi remplir en premier, par exemple les seules lignes `C1`.

## Exporter ce qu'il reste à remplir

Pour envoyer au partenaire la liste à jour, d'après ce que le jeu contient vraiment (dictionnaire, `definitions.json` et `fiches.json`) :

```bash
dart run tool/exporter_a_remplir.dart
```

Le fichier `docs/tasks/a-remplir.csv` a les 6 colonnes (`indice_origine` comprise). Il ne contient que les mots **sans étymologie** : un mot qui a déjà sa définition la garde dans la colonne `definition`. Il se remplit avec les mêmes règles et se réimporte tel quel.

Pour envoyer un lot plutôt que tout le fichier :

```bash
dart run tool/exporter_a_remplir.dart --categories=C1,C2 --limite=500 --saut=0 --sortie=docs/tasks/lot-1.csv
```

| Option | Rôle |
| --- | --- |
| `--categories=C1,C2` | Garder seulement ces degrés |
| `--limite=500` | Un lot de 500 lignes |
| `--saut=500` | Commencer après les 500 premières lignes (le lot suivant) |
| `--sortie=chemin` | Où écrire le fichier |

Le fichier est refait à chaque export : exporter de nouveau après chaque import pour ne renvoyer que ce qui manque.

## Le fichier des textes remplis

Les textes déjà remplis vivent dans **`docs/tasks/definitions-remplies.csv`** (6 colonnes, uniquement les lignes remplies). Ce fichier est **cumulatif** : `assets/donnees/definitions.json` est refait à chaque import à partir d'un seul CSV, donc on y ajoute chaque nouveau lot au lieu d'en importer un à part.

```bash
dart run tool/importer_definitions.dart docs/tasks/definitions-remplies.csv
```

Lots 1 et 2 (200 mots C1 courants) : rédigés par Claude, **à relire**. Les définitions portent « définition à relire » dans le jeu ; les étymologies et les indices n'ont pas de marque, donc les vérifier avant diffusion. Chaque mot dont l'étymologie n'était pas sûre a été laissé sans étymologie (GARS, RAT, PIQUER, PETIT, QUE, CHAQUE, TOP, et dans le lot 2 SORTIR, DÈS, GARÇON, GAUCHE, MEC, MAUVAIS, TÔT, BOULOT, RÊVE, JOUE, HEIN, AURA). Ces mots reviennent à chaque export : leur étymologie est à fournir par une source ou une relecture.

## Les formes depuis le Wiktionnaire

Les formes conjuguées ou accordées (près de 90 % de C5) n'ont pas besoin d'être écrites à la main : leur définition se déduit de leur lemme, dans le Wiktionnaire. Trois étapes :

```bash
# 1. Télécharger le dump (≈ 900 Mo) dans un dossier à part
curl -O https://dumps.wikimedia.org/frwiktionary/latest/frwiktionary-latest-pages-articles.xml.bz2

# 2. Lister les mots à remplir, puis extraire leurs pages du dump (quelques minutes)
dart run tool/exporter_a_remplir.dart --sortie=/chemin/a-remplir.csv
python3 -I tool/extraire_wiktionnaire.py frwiktionary-latest-pages-articles.xml.bz2 /chemin/a-remplir.csv /chemin/extrait.jsonl

# 3. Fabriquer assets/donnees/formes.json (refait entièrement à chaque lancement)
dart run tool/importer_wiktionnaire.dart /chemin/extrait.jsonl
```

`formes.json` ne stocke que le lemme et un numéro de description (3 Mo au lieu de 16) : le jeu refait la phrase « Forme de « lemme » : description. » et « Son origine est celle de « lemme ». », sans indice d'origine. Les mots qui sont à la fois une forme et un mot à part entière (« donne », « livre »…) ne sont **pas** traités : ils attendent une définition à la main. Un texte de `definitions.json`, du dictionnaire ou des fiches passe toujours avant une forme. Licence et crédits : [Sources](../sources.md).

## Importer dans le jeu

```bash
dart run tool/importer_definitions.dart
```

```bash
flutter test
```

- Seules les lignes qui ont une définition ou une étymologie sont importées : on peut importer au fur et à mesure.
- Les lignes fautives sont listées avec leur numéro et ne sont pas importées ; les autres le sont.
- `assets/donnees/definitions.json` est refait à chaque fois à partir du CSV : garder les textes déjà saisis dans le CSV.
- Le dictionnaire existant reste prioritaire : le CSV ne remplit que ses manques.
- Les définitions importées portent la mention « définition à relire ».

## Ouvrir dans un tableur

À l'import, choisir « autre séparateur » `|`, l'encodage UTF-8, et **aucun** délimiteur de texte.
