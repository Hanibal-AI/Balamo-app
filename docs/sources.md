# Sources et licences

D'où viennent les textes de Balamo, et ce que leur licence demande.

## Le Wiktionnaire français

Une partie des définitions et des étymologies vient du [Wiktionnaire](https://fr.wiktionary.org), importées par `tool/importer_wiktionnaire.dart` à partir du dump officiel (`dumps.wikimedia.org/frwiktionary`).

- **Licence :** [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/deed.fr). Elle impose de **citer la source** et de partager les adaptations sous la même licence.
- **Ce qui en vient aujourd'hui :** les définitions des **formes conjuguées ou accordées** (« Forme de « gicler » : troisième personne du singulier de l'imparfait de l'indicatif »), reformulées à partir de la ligne du Wiktionnaire. L'étymologie de ces formes renvoie au mot de départ.
- **À faire dans l'app :** un écran « Crédits » (ou une mention dans « Règles et points ») qui cite le Wiktionnaire et sa licence, avant toute publication qui contient ces textes. Voir [la roadmap](roadmap.md).

## Les textes rédigés pour Balamo

- `assets/donnees/balamo.json` : le dictionnaire de départ, issu du prototype « Le ForMika ».
- `assets/donnees/fiches.json` : les fiches complètes rendues par le partenaire (`docs/informations/mots-remplis.json`), qui cite ses propres sources dans chaque fiche.
- `docs/tasks/definitions-remplies.csv` : les définitions, étymologies et indices écrits par lots. Les lots 1 et 2 ont été rédigés par Claude, à relire.
